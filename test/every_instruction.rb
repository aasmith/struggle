# Every instruction that a player could ever send, no matter what the game is waiting for.
# Finds out if the game accepts something that isn't in its list of legal moves, as the
# player would never be shown it.
#
# Tries influence one point at a time, and also as much as there is in the country, as
# some events are for all of it.

class EveryInstruction

  Missing  = Class.new(StandardError)
  Repeated = Class.new(StandardError)
  Unknown  = Class.new(StandardError)

  I = Instructions
  C = Events::CardEvents

  attr_reader :game

  def initialize(game)
    @game  = game
    @fixed = {}
  end

  # Raises an error if the game would accept anything that it doesn't list, or if two of the
  # moves are described in the same way, as the player couldn't tell them apart.
  #
  # Also if it lists something that isn't here, as then this isn't every instruction.

  def check(arbitrator)
    legal_moves = game.legal_moves

    listed   = legal_moves.map { |move| parts(move.instruction, move.player) }
    accepted = accepted_by(arbitrator)

    missing = (accepted - listed).reject do |instruction|
      several_points?(instruction, accepted)
    end

    descriptions = legal_moves.map { |move| game.describe(move) }

    fail_with Missing,  arbitrator, missing
    fail_with Unknown,  arbitrator, listed - accepted
    fail_with Repeated, arbitrator, descriptions.tally.select { |_, n| n > 1 }.keys
  end

  def fail_with(error, arbitrator, instructions)
    return if instructions.empty?

    raise error, "#{arbitrator.class}: " +
      instructions.first(5).map(&:inspect).join(", ")
  end

  # The same as Engine#accepts?, but much faster when there are this many.

  def accepted_by(arbitrator)
    player = arbitrator.player

    accepted = all_for(player, arbitrator).select do |instruction|
      move = Move.new(player: player, instruction: instruction)

      game.engine.acceptable_anytime?(move, arbitrator) ||
        game.engine.acceptable?(move, arbitrator)
    end

    accepted.map { |instruction| parts(instruction, player) }
  end

  # Several points at once don't have to be listed, if they can also be moved one at a
  # time. That one does.

  def several_points?(instruction, accepted)
    instruction_class, arguments = instruction

    arguments.fetch(:amount, 1) > 1 &&
      accepted.include?([instruction_class, { **arguments, amount: 1 }])
  end

  # What the instruction is, so that two of them can be compared. It can leave out the
  # player, as the move fills it in.

  def parts(instruction, player)
    arguments = instruction.class.arguments.to_h do |name|
      [name, instruction.send(name)]
    end

    arguments[:player] ||= player if arguments.key?(:player)

    [instruction.class, arguments]
  end

  def all_for(player, arbitrator)
    relocating = Arbitrators::RelocateInfluence === arbitrator

    [
      *fixed(player),
      *with_influence,
      *(relocations(player) if relocating)
    ]
  end

  # The ones that are always the same, so they only have to be created once.

  def fixed(player)
    @fixed[player] ||= [
      I::Noop.new,
      I::ImproveDefcon.new(amount: 1),
      I::DegradeDefcon.new,
      C::OlympicGames::Participate.new,
      C::OlympicGames::Boycott.new,
      C::Wargames::AwardVpAndEndGame.new,
      *(1..5).map { |amount| I::SetDefcon.new(amount: amount) },
      *REGIONS.map { |name| C::Chernobyl::DesignateRegion.new(region_name: name) },
      *with_a_card(player),
      *with_a_country(player)
    ].each { |i| i.player ||= player if i.respond_to?(:player=) }
  end

  def with_a_card(player)
    game.cards.map(&:ref).flat_map do |ref|
      [
        I::ChooseHeadline.new(player: player, card_ref: ref),
        I::ReclaimCard.new(player: player, card_ref: ref),
        I::DiscardFromHand.new(player: player, card_ref: ref),
        I::DiscardFromHand.new(player: player.opponent, card_ref: ref),
        C::MissileEnvy::ExchangeCard.new(player: player, card_ref: ref),
        *OPERATIONS_OR_EVENT.map do |action|
          I::PlayCard.new(player: player, card_ref: ref, card_action: action)
        end
      ]
    end
  end

  def with_a_country(player)
    invasions = [C::BrushWar, C::IndoPakistaniWar, C::IranIraqWar].map do |war|
      war::Invasion
    end

    free_moves = [COUP, INFLUENCE, REALIGNMENT].map do |operation|
      I::FreeMove.new(player: player, operation: operation)
    end

    free_moves + game.countries.map(&:name).flat_map do |name|
      [
        I::Coup.new(player: player, country_name: name),
        I::Realignment.new(player: player, country_name: name),
        C::CubanMissileCrisis::RemoveMissiles.new(
          player: player, country_name: name
        ),
        *invasions.map { |invasion| invasion.new(country_name: name) }
      ]
    end
  end

  def with_influence
    [US, USSR].product(game.countries.to_a).flat_map do |influence, country|
      [1, country.influence(influence)].uniq.flat_map do |amount|
        [I::AddInfluence, I::RemoveInfluence].map do |instruction|
          instruction.new(
            influence: influence, amount: amount, country_name: country.name
          )
        end
      end
    end
  end

  def relocations(player)
    names = game.countries.map(&:name)

    names.product(names).map do |from, to|
      I::RelocateInfluence.new(influence: player, amount: 1, from: from, to: to)
    end
  end

end
