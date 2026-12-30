require "helper"
require "game_checks"

# Plays complete games by making random moves. Finds moves that crash the game,
# or that leave it waiting for a move that nobody can make.
#
# Also checks the state of the game after every move, see GameChecks. That finds
# cards that go missing, for example, but can't tell if every rule is being
# followed. That needs a proper test.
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
            1..25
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

    attr_reader :seed, :rng, :game, :checks, :moves

    def initialize(seed)
      @seed   = seed
      @rng    = Random.new(seed)
      @game   = Game.new(rng: rng)
      @checks = GameChecks.new(game)
      @moves  = []
    end

    def play
      game.start

      while arbitrator = game.hint
        raise Stuck, "Still going" if moves.size >= MAX_MOVES

        checks.before_move(arbitrator)
        make_move arbitrator
        checks.after_move
      end

      checks.after_game(moves.last)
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

      unless rng.rand(10).zero?
        candidates = candidates.partition { |move| !reckless? move }.flatten
      end

      before = checks.snapshot

      candidates.each do |move|
        moves << move
        game.accept move

        return if move.executed?

        checks.after_rejected_move(before)
        moves.pop
      end

      raise Stuck, "No move is accepted by #{arbitrator.class}"
    end

    # Couping a battleground at DEFCON 2 loses the game, as does any coup in a
    # crisis, or holding on to a scoring card.
    def reckless?(move)
      case instruction = move.instruction
      when Instructions::Coup
        in_crisis?(move.player) ||
          game.defcon.value == 2 &&
            game.countries.find(instruction.country_name).battleground?

      when Instructions::PlayCard
        holding_scoring_card?(move.player) && !scoring?(instruction.card_ref)
      end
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
        play_cards(arbitrator,
                   OPERATIONS_OR_EVENT.map { |a| [arbitrator.card_ref, a] })
      else
        first_plays(arbitrator)
      end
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

    def holding_scoring_card?(player)
      game.hand(player).any?(&:scoring?)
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
