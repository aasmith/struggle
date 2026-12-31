require "helper"
require "game_checks"
require "referee"
require "scorekeeper"

# Plays complete games by making random moves. Finds moves that crash the game,
# or that leave it waiting for a move that nobody can make.
#
# Also checks the state of the game after every move, see GameChecks. That finds
# cards that go missing, for example. A Referee checks that moves follow the rules,
# and a Scorekeeper checks the points. Anything else needs a proper test, such as
# what each event does.
#
# The game is also sent a broken version of every move first. They all have to be
# rejected, without raising an error or changing anything.
#
# The test suite always plays the same few games, so it won't fail at random.
# To look for new problems, play lots of new games:
#
#   rake fuzz
#   GAMES=5000 rake fuzz
#
# Each game has a seed, which is shown when the game fails. To repeat it:
#
#   GAME_SEED=123 rake fuzz

class RandomPlayTest < Struggle::Test

  SEEDS = if ENV["GAME_SEED"]
            [Integer(ENV["GAME_SEED"])]
          elsif ENV["GAMES"]
            Array.new(Integer(ENV["GAMES"])) { rand(2**32) }
          else
            1..12
          end

  def test_random_games_reach_an_ending
    SEEDS.each do |seed|
      random_game = RandomGame.new(seed)

      begin
        random_game.play
      rescue => error
        flunk random_game.describe(error)
      end

      assert random_game.finished?, "Game #{seed} stopped before the end"
    end
  end

  class RandomGame

    Stuck = Class.new(StandardError)

    # A game that lasts all ten turns takes a few hundred moves.
    MAX_MOVES = 2_000

    # Cards that affect each other, but hardly ever come up together by chance.
    ENTANGLED = [
      %w(WeWillBuryYou UnIntervention U2Incident StarWars GrainSalesToSoviets
         MissileEnvy FiveYearPlan),

      %w(FlowerPower UnIntervention CampDavidAccords AnEvilEmpire ArabIsraeliWar
         KoreanWar BrushWar IndoPakistaniWar IranIraqWar),

      %w(BearTrap Quagmire MissileEnvy RedScarePurge Containment BrezhnevDoctrine
         AsiaScoring EuropeScoring MiddleEastScoring),

      %w(CubanMissileCrisis NuclearSubs LoneGunman CiaCreated Junta
         TearDownThisWall OrtegaElectedInNicaragua SaltNegotiations),

      %w(Defectors FiveYearPlan StarWars GrainSalesToSoviets MissileEnvy
         AskNotWhatYourCountry SaltNegotiations Terrorism AldrichAmesRemix),

      %w(FormosanResolution ShuttleDiplomacy AsiaScoring MiddleEastScoring
         EuropeScoring SoutheastAsiaScoring)
    ]

    Gullible = Class.new(StandardError)

    # What a broken move has instead of a card, country, player or amount.
    JUNK = [nil, "junk", :junk, 1.5, -1]

    # It makes no difference what a player sends for these. The game sets them itself,
    # apart from the label, which is only for the log.
    IGNORED = %i(ops_value ops_counter free label)

    attr_reader :seed, :rng, :mischief, :game, :checks, :referee, :scorekeeper,
                :moves, :carelessness, :favourites, :favourite_regions

    def initialize(seed)
      @seed = seed
      @rng  = Random.new(seed)

      # Broken moves have their own, so that they don't affect the rest of the game.
      @mischief = Random.new(seed)

      die = Referee::RecordedDie.new(Die.new(rng))

      @game        = Game.new(rng: rng, die: die)
      @checks      = GameChecks.new(game)
      @referee     = Referee.new(game, die)
      @scorekeeper = Scorekeeper.new(game)
      @moves       = []

      # How often a player doesn't think about their move. Most games are careful,
      # so that they get as far as the Late War. The others show what happens when
      # things go wrong.
      @carelessness = rng.rand(4).zero? ? 0.1 : 0

      # Half of the games are ordinary. In the others, the players are given some
      # entangled cards every turn, and like to play them.
      @favourites = rng.rand(2).zero? ? [] : ENTANGLED.sample(random: rng)
      @last_turn_stacked = nil

      # Influence is usually spread too thinly for anyone to control a region. In
      # half of the games, each player tries to take over one of them.
      @favourite_regions =
        if rng.rand(2).zero?
          {}
        else
          [US, USSR].to_h { |player| [player, REGIONS.sample(random: rng)] }
        end
    end

    def play
      game.start

      while arbitrator = game.hint
        raise Stuck, "Still going" if moves.size >= MAX_MOVES

        stack_the_deck if start_of_turn?(arbitrator)

        checks.before_move(arbitrator)
        referee.before_move(arbitrator)
        scorekeeper.before_move(arbitrator)

        make_move arbitrator

        checks.after_move
        referee.after_move(moves.last)
        scorekeeper.after_move(moves.last)
      end

      checks.after_game(moves.last)
    end

    def start_of_turn?(arbitrator)
      Arbitrators::HeadlineChoice === arbitrator &&
        game.turn.number != @last_turn_stacked
    end

    # Swaps any favourite cards in the deck or the discards with a card from one of
    # the hands. Every card is still in one place, and hands are the same size.
    def stack_the_deck
      @last_turn_stacked = game.turn.number

      deck = game.deck.instance_variable_get(:@cards)

      [deck, game.discards].each do |pile|
        wanted = pile.select { |card| favourites.include?(card.ref) }

        wanted.each { |card| swap_into_hand(card, pile) }
      end

      deck.shuffle!(random: rng) if favourites.any?
    end

    def swap_into_hand(card, pile)
      player = [US, USSR].sample(random: rng)
      others = game.hand(player).reject { |c| favourites.include?(c.ref) }

      return if others.empty?

      unwanted = others.sample(random: rng)

      game.hands.remove(player, unwanted)
      game.hands.add(player, card)

      pile.delete(card)
      pile << unwanted
    end

    # The game was either won or drawn. There is always a reason, even for a
    # draw.
    def finished?
      game.victory.reason
    end

    # Tries moves until one is accepted.
    #
    # Most games would end within a few turns if every move was truly random,
    # so moves that are likely to lose the game are usually left until last.
    def make_move(arbitrator)
      candidates = moves_for(arbitrator) + anytime_moves(arbitrator)
      candidates = candidates.shuffle(random: rng)

      if rng.rand(2).zero?
        candidates = candidates.partition { |move| favourite? move }.flatten
      end

      unless rng.rand < carelessness
        candidates = candidates.partition { |move| !reckless? move }.flatten
      end

      before = checks.snapshot

      candidates.each do |move|
        send_broken_version_of(move, before)

        moves << move
        game.accept move

        return if move.executed?

        checks.after_rejected_move(before)
        moves.pop
      end

      raise Stuck, "No move is accepted by #{arbitrator.class}"
    end

    def send_broken_version_of(move, before)
      moves << broken_version_of(move)
      game.accept moves.last

      raise Gullible, "A broken move was accepted" if moves.last.executed?

      checks.after_rejected_move(before)
      moves.pop
    end

    # A copy of the move, where one part of it is wrong.
    def broken_version_of(move)
      copy = Move.new(player: move.player, instruction: move.instruction.dup)

      part = [:move, *parts_of(copy.instruction)].sample(random: mischief)

      if part == :move
        copy.player = JUNK.sample(random: mischief)
      else
        value = copy.instruction.send(part)

        copy.instruction.send("#{part}=", junk_for(part, value))
      end

      copy
    end

    def junk_for(part, value)
      junk = JUNK.dup

      # The game fills in a missing player, so that isn't broken.
      junk.delete(nil) if part == :player

      # An amount of 1.0 is easy to miss, as it's equal to 1.
      junk << value.to_f if Integer === value

      junk.sample(random: mischief)
    end

    # Includes anything that is inherited, such as the country for a war.
    def parts_of(instruction)
      instruction.class.ancestors.grep(Class).flat_map(&:arguments) - IGNORED
    end

    # Uses one of the favourite cards for its event, or helps the player to control
    # their favourite region.
    def favourite?(move)
      instruction = move.instruction

      case instruction
      when Instructions::AddInfluence
        country = game.countries.find(instruction.country_name)

        country.in?(favourite_regions[move.player]) &&
          !country.controlled_by?(move.player)
      when Instructions::ChooseHeadline
        favourites.include?(instruction.card_ref)
      when Instructions::PlayCard
        instruction.card_action == EVENT &&
          favourites.include?(instruction.card_ref) ||
          instruction.card_action == INFLUENCE && favourite_regions.any?
      end
    end

    # Is this move likely to end the game? Usually by nuclear war, no matter who
    # would win, or by holding on to a scoring card for too long.
    def reckless?(move)
      player      = move.player
      instruction = move.instruction

      case instruction
      when Instructions::Coup
        !safe_to_coup?(player, instruction.country_name)

      when Instructions::FreeMove
        instruction.operation == COUP && !safe_coup_exists?(player)

      when Instructions::ChooseHeadline
        lowers_defcon?(instruction.card_ref)

      when Instructions::Noop, Instructions::DiscardFromHand
        neglects_scoring_cards?(player)

      when Instructions::PlayCard
        neglects_scoring_cards?(player, instruction.card_ref) ||
          instruction.card_action == COUP && !safe_coup_exists?(player) ||
          instruction.card_action != SPACE &&
            event_happens?(player, instruction) &&
            lowers_defcon?(instruction.card_ref)

      when Instructions::SetDefcon
        instruction.amount == 1

      when Instructions::DegradeDefcon, Events::CardEvents::OlympicGames::Boycott
        game.defcon.value == 2
      end
    end

    # A coup in a battleground at DEFCON 2 is nuclear war, and so is any coup in a
    # crisis.
    def safe_to_coup?(player, country_name)
      return false if in_crisis?(player)

      game.defcon.value > 2 ||
        !game.countries.find(country_name).battleground?
    end

    def safe_coup_exists?(player)
      game.countries.any? do |country|
        country.presence?(player.opponent) &&
          !game.defcon.affects?(country) &&
          safe_to_coup?(player, country.name)
      end
    end

    # These events always lower DEFCON by one, except for Olympic Games, which is
    # up to the opponent.
    LOWERS_DEFCON = %w(
      DuckAndCover OlympicGames SovietsShootDownKal007 WeWillBuryYou
    )

    def lowers_defcon?(card_ref)
      game.defcon.value == 2 && LOWERS_DEFCON.include?(card_ref)
    end

    # The event of an opponent's card happens even if it is played for operations.
    def event_happens?(player, instruction)
      card = game.cards.find_by_ref(instruction.card_ref)

      instruction.card_action == EVENT || card.side == player.opponent
    end

    # Every action round that is left is needed for a scoring card, but the player
    # wants to use this one for something else. That could be another card, passing,
    # or discarding a card to escape from a trap.
    def neglects_scoring_cards?(player, card_ref = nil)
      return false unless start_of_round?

      scoring_cards = game.hand(player).select(&:scoring?).map(&:ref)

      scoring_cards.any? &&
        scoring_cards.size >= game.rounds_left.for(player) &&
        !scoring_cards.include?(card_ref)
    end

    def start_of_round?
      arbitrator = game.hint

      Arbitrators::CardPlay === arbitrator &&
        !(Events::CardEvents::GrainSalesToSoviets::DrawnCardPlay === arbitrator) &&
        arbitrator.previous_card.nil?
    end

    def in_crisis?(player)
      game.events_this_turn.affecting(player).include?("CubanMissileCrisis")
    end

    # Moves that can be made before the one that the game is waiting for.
    def anytime_moves(arbitrator)
      return [] unless in_crisis?(arbitrator.player)

      ["Cuba", "Turkey", "West Germany"].map do |country_name|
        move(
          arbitrator,
          Events::CardEvents::CubanMissileCrisis::RemoveMissiles.new(
            player: arbitrator.player, country_name: country_name
          )
        )
      end
    end

    # Every move that is worth trying. These are allowed by the rules, but may
    # not be possible right now.
    def moves_for(arbitrator)
      if Arbitrators::Proxy === arbitrator
        choices = arbitrator.choices.flat_map { |choice| moves_for choice }
        choices << move(arbitrator, Instructions::Noop.new)
      else
        instructions = instructions_for(arbitrator)
        instructions << Instructions::Noop.new if can_stop?(arbitrator)

        instructions.map { |i| move(arbitrator, i) }
      end
    end

    def can_stop?(arbitrator)
      case arbitrator
      when Arbitrators::ChangeInfluence
        arbitrator.optional
      when Arbitrators::StoppingEarly
        arbitrator.ops_counter.any_spent?
      end
    end

    def move(arbitrator, instruction)
      Move.new(player: arbitrator.player, instruction: instruction)
    end

    def instructions_for(arbitrator)
      player = arbitrator.player

      case arbitrator
      when Arbitrators::TrappedCardPlay
        scoring_cards = game.hand(player).select(&:scoring?)

        [
          *discards_from_hand(player),
          *play_cards(arbitrator, scoring_cards.map { |c| [c.ref, EVENT] }),
          Instructions::Noop.new
        ]

      when Arbitrators::CardPlay
        card_plays(arbitrator) << Instructions::Noop.new

      when Arbitrators::HeadlineChoice
        game.hand(player).map do |card|
          Instructions::ChooseHeadline.new(player: player, card_ref: card.ref)
        end

      when Arbitrators::DiscardChoice, Arbitrators::DiscardToPrevent
        discards_from_hand(player) << Instructions::Noop.new

      when Events::CardEvents::AldrichAmesRemix::OpponentDiscardChoice
        discards_from_hand(player.opponent)

      when Events::CardEvents::LatinAmericanDebtCrisis::DoubleInfluence
        arbitrator.country_names.map do |name|
          Instructions::AddInfluence.new(
               influence: player,
                  amount: game.countries.find(name).influence(player),
            country_name: name
          )
        end

      when Events::CardEvents::UnIntervention::OpponentCardPlay
        game.hand(player).flat_map do |card|
          plays = arbitrator.class::CARD_ACTIONS.map { |a| [card.ref, a] }

          play_cards(arbitrator, plays) << Instructions::DiscardFromHand.new(
            player: player, card_ref: card.ref
          )
        end

      when Events::CardEvents::MissileEnvy::ExchangeChoice
        arbitrator.card_refs.map do |card_ref|
          Events::CardEvents::MissileEnvy::ExchangeCard.new(
            player: player, card_ref: card_ref
          )
        end

      when Events::CardEvents::StarWars::DiscardedEventChoice
        play_cards(arbitrator, game.discards.map { |card| [card.ref, EVENT] })

      when Arbitrators::ReclaimChoice
        reclaims = game.discards.map do |card|
          Instructions::ReclaimCard.new(player: player, card_ref: card.ref)
        end

        reclaims << Instructions::Noop.new

      when Arbitrators::EraseInfluence
        arbitrator.country_names.map do |name|
          country = game.countries.find(name)

          Instructions::RemoveInfluence.new(
               influence: arbitrator.influence,
                  amount: country.influence(arbitrator.influence),
            country_name: name
          )
        end

      when Arbitrators::RegionChoice
        REGIONS.map do |region_name|
          arbitrator.region_instruction.new(region_name: region_name)
        end

      when Arbitrators::RelocateInfluence
        present = game.countries.select { |c| c.presence?(player) }

        # There are far too many combinations to try all of them.
        relocations = present.map do |country|
          Instructions::RelocateInfluence.new(
            influence: player,
               amount: 1,
                 from: country.name,
                   to: all_country_names.sample(random: rng)
          )
        end

        relocations << Instructions::Noop.new

      when Arbitrators::RemoveInfluence
        present = arbitrator.country_names.select do |name|
          game.countries.find(name).presence?(arbitrator.influence)
        end

        influence(Instructions::RemoveInfluence, arbitrator, present)

      when Arbitrators::AddInfluence
        influence(Instructions::AddInfluence, arbitrator,
                  arbitrator.country_names)

      when Arbitrators::AddRestrictedInfluence
        influence(Instructions::AddInfluence, arbitrator, all_country_names)

      when Arbitrators::Coup
        country_names(arbitrator).map do |name|
          Instructions::Coup.new(player: player, country_name: name)
        end

      when Arbitrators::Realignment
        country_names(arbitrator).map do |name|
          Instructions::Realignment.new(player: player, country_name: name)
        end

      when Arbitrators::FreeMove
        arbitrator.only.map do |operation|
          Instructions::FreeMove.new(player: player, operation: operation)
        end

      when Arbitrators::War
        arbitrator.country_names.map do |name|
          arbitrator.war_instruction.new(country_name: name)
        end

      when Arbitrators::AdjustDefcon
        [
          Instructions::ImproveDefcon.new(amount: 1),
          Instructions::DegradeDefcon.new,
          Instructions::Noop.new
        ]

      when Arbitrators::Basic
        arbitrator.allows.flat_map do |instruction|
          if instruction == Instructions::SetDefcon
            (1..5).map { |amount| instruction.new(amount: amount) }
          else
            instruction.new
          end
        end

      else
        raise Stuck, "Don't know how to play #{arbitrator.class}"
      end
    end

    def discards_from_hand(player)
      game.hand(player).map do |card|
        Instructions::DiscardFromHand.new(player: player, card_ref: card.ref)
      end
    end

    def influence(instruction, arbitrator, names)
      names.map do |name|
        instruction.new(
             influence: arbitrator.influence,
                amount: 1,
          country_name: name
        )
      end
    end

    def country_names(arbitrator)
      [*(arbitrator.country_names || all_country_names)]
    end

    def all_country_names
      game.countries.map(&:name)
    end

    def card_plays(arbitrator)
      if arbitrator.previous_card
        second_plays(arbitrator)
      elsif Events::CardEvents::GrainSalesToSoviets::DrawnCardPlay === arbitrator
        drawn_card_plays(arbitrator)
      else
        first_plays(arbitrator)
      end
    end

    # The player can also use UN Intervention from their own hand.
    def drawn_card_plays(arbitrator)
      plays = OPERATIONS_OR_EVENT.map { |a| [arbitrator.card_ref, a] }

      if game.hand(arbitrator.player).map(&:ref).include?("UnIntervention")
        plays << ["UnIntervention", EVENT]
      end

      play_cards(arbitrator, plays)
    end

    def first_plays(arbitrator)
      plays = game.hand(arbitrator.player).flat_map do |card|
        actions = card.scoring? ? [EVENT] : OPERATIONS_OR_EVENT

        actions.map { |action| [card.ref, action] }
      end

      plays += OPERATIONS.map { |operation| ["TheChinaCard", operation] }

      play_cards(arbitrator, plays)
    end

    # The other half of playing an opponent's card. The card can't be spaced if
    # the event has already happened.
    def second_plays(arbitrator)
      actions = if arbitrator.previous_action == EVENT
                  OPERATIONS - [SPACE]
                else
                  [EVENT]
                end

      play_cards(arbitrator, actions.map { |a| [arbitrator.previous_card, a] })
    end

    def play_cards(arbitrator, plays)
      plays.map do |card_ref, action|
        Instructions::PlayCard.new(
               player: arbitrator.player,
             card_ref: card_ref,
          card_action: action
        )
      end
    end

    def scoring?(card_ref)
      game.cards.find_by_ref(card_ref).scoring?
    end

    def describe(error)
      <<-MESSAGE
Game #{seed} failed in turn #{game.turn.number.inspect}

#{error.class}: #{error.message}
#{error.backtrace.first(8).map { |line| "    #{line}" }.join("\n")}

Last moves:
#{moves.last(8).map { |move| "    #{move}" }.join("\n")}
      MESSAGE
    end

  end

end
