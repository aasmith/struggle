# Works out what a move should do, and compares it with what the game did.
#
# This is written from the rulebook, and doesn't use the game's own code for any of
# the rules that it checks. Otherwise it would make the same mistakes. It only reads
# facts, such as how much influence is in a country.
#
# Doesn't know what events do, except for a few that change these rules. They have
# their own tests.

class Referee

  Disagrees = Class.new(StandardError)

  # Remembers what was rolled, so that the referee can use the same rolls.

  class RecordedDie

    attr_reader :rolls

    def initialize(die)
      @die = die
      @rolls = []
    end

    def roll
      @die.roll.tap { |number| rolls << number }
    end

  end

  # The countries as they were at some point in the game.

  class Board

    def initialize(countries)
      @countries = countries.to_h { |country| [country.name, country.dup] }
    end

    def [](name)
      @countries.fetch(name)
    end

    def countries
      @countries.values
    end

    def neighbors(country)
      country.neighbors.map { |name| self[name] }
    end

    # Enough influence for the stability of the country, and that much more than
    # the opponent.

    def controls?(player, country)
      lead = country.influence(player) - country.influence(player.opponent)

      lead >= country.stability
    end

  end

  # What a player has to spend, and the countries that they have spent it in.

  class Operations

    attr_reader :used

    # The +events+ are those affecting the player, listed once for each time that
    # they were played.

    def initialize(printed_value, events, china_card: false)
      @printed_value = printed_value
      @events = events
      @china_card = china_card
      @used = []
    end

    # The limit of 4 only applies to Containment and Brezhnev Doctrine. The bonuses
    # are only for spending every point in the region. See DESIGN.md.
    #
    # There are no +countries+ for the space race.

    def value(countries = [])
      value = @printed_value

      value += @events.count("Containment")
      value += @events.count("BrezhnevDoctrine")
      value -= @events.count("RedScarePurge")

      value = [value, 4].min

      value += 1 if @china_card && all_in?(Asia, countries)

      if all_in?(SoutheastAsia, countries)
        value += @events.count("VietnamRevolts")
      end

      [value, 1].max
    end

    def all_in?(region, countries)
      countries.any? && countries.all? { |country| country.in?(region) }
    end

    def spend(points, country)
      used.concat([country] * points)
    end

    def overspent?
      used.size > value(used)
    end

  end

  attr_reader :game, :die

  def initialize(game, die)
    @game = game
    @die = die
  end

  # The game is waiting for a move from the arbitrator. Remembers how things are,
  # as a lot can happen before it waits again.

  def before_move(arbitrator)
    # A player can do something else first, such as cancel the Cuban Missile Crisis.
    # The game then waits for the same card again, but it isn't a new round.
    still_waiting = arbitrator.equal?(@arbitrator)

    @arbitrator = arbitrator

    @board  = Board.new(game.countries)
    @defcon = game.defcon.value

    @rolls_so_far   = die.rolls.size
    @history_so_far = history.size

    @events = players.to_h do |player|
      [player, game.events_this_turn.affecting(player)]
    end

    @coup_modifiers = players.to_h do |player|
      [player, game.events_this_turn.modifiers(player, CoupModifier)]
    end

    @space_race = players.to_h { |p| [p, game.space_race.position(p)] }
    @attempts   = players.to_h { |p| [p, game.space_race.attempts(p)] }

    @start_of_round = @board if start_of_round? && !still_waiting
    @starting_board = game.headline_phase.active? ? headline_start : @start_of_round
  end

  def after_move(move)
    @player = move.player

    case move.instruction
    when Instructions::PlayCard, Instructions::FreeMove
      begin_operations(move.instruction)
      check_space_race if spacing?(move.instruction)
    when Instructions::AddInfluence
      check_influence(move.instruction) if placing_with_operations?
    when Instructions::Coup
      check_coup(move.instruction)
    when Instructions::Realignment
      check_realignment(move.instruction)
    end
  end

  private

  attr_reader :player

  def rule(message, followed)
    raise Disagrees, "#{player} #{message}" unless followed
  end

  def expect(what, expected, actual)
    return if expected == actual

    raise Disagrees, "#{what} by #{player} should be #{expected.inspect}, " \
                     "not #{actual.inspect}"
  end

  ## Operations

  def begin_operations(instruction)
    case instruction
    when Instructions::PlayCard
      return if instruction.card_action == EVENT

      card = game.cards.find_by_ref(instruction.card_ref)

      @operations = Operations.new(
        card.ops!, @events[player], china_card: card.ref == "TheChinaCard"
      )

    when Instructions::FreeMove
      @operations = Operations.new(@arbitrator.ops, @events[player])
    end
  end

  # These give a free coup or realignment, using the value of their own card. The
  # player doesn't choose to conduct operations first.

  FREE_COUP_EVENTS = %w(Junta OrtegaElectedInNicaragua TearDownThisWall)

  def begin_free_operations
    return if @free_operations.equal?(@arbitrator)

    @free_operations = @arbitrator

    # The coup can end a headline, so another event may have happened since.
    event = history.first(@history_so_far).reverse_each.lazy.
      map { |item| item.class.name.split("::").last }.
      find { |name| FREE_COUP_EVENTS.include?(name) }

    card = game.cards.find_by_ref(event)

    @operations = Operations.new(card.ops!, @events[player])
  end

  def free?
    Arbitrators::Proxy === @arbitrator
  end

  ## Influence, see 6.1

  def placing_with_operations?
    Arbitrators::AddRestrictedInfluence === @arbitrator
  end

  def check_influence(instruction)
    country = @board[instruction.country_name]

    rule "can't reach #{country.name}", reachable?(country.name)

    # The price can change after each marker, by breaking the opponent's control.
    instruction.amount.times do
      price = @board.controls?(player.opponent, country) ? 2 : 1

      country.add_influence(player, 1)
      @operations.spend(price, country)
    end

    rule "spent #{@operations.used.size} points, but only has " \
         "#{@operations.value(@operations.used)}", !@operations.overspent?
  end

  # Depends on where the player had influence when the round or headline began.

  def reachable?(name)
    country = @starting_board[name]

    country.adjacent_superpower == player ||
      country.influence(player) > 0 ||
      @starting_board.neighbors(country).any? { |c| c.influence(player) > 0 }
  end

  # The game doesn't always wait for a move before a headline, so this has to trust
  # what it says.

  def headline_start
    Board.new(game.original_countries.countries || game.countries)
  end

  ## Coups, see 6.3

  def check_coup(instruction)
    begin_free_operations if free?

    country = @board[instruction.country_name]

    check_target(country)

    if @events[player].include?("CubanMissileCrisis")
      expect "The winner after a coup in the crisis", player.opponent,
        game.victory.winner

      return
    end

    value     = @operations.value([country])
    modifiers = @coup_modifiers[player].select { |m| m.applies_to?(country) }

    roll   = rolls.first + modifiers.sum(&:amount)
    result = [roll + value - country.stability * 2, 0].max

    removed = [result, country.influence(player.opponent)].min

    expect "The coup in #{country.name}",
      changes(country, player.opponent => -removed, player => result - removed),
      actual_changes

    check_coup_and_defcon(country)
    check_coup_and_military_ops(value)
  end

  def check_coup_and_defcon(country)
    nuclear_subs = player.us? && @events[US].include?("NuclearSubs")

    expect "DEFCON lost after the coup",
      country.battleground? && !nuclear_subs ? 1 : 0,
      effects.grep(Instructions::DegradeDefcon).size
  end

  # Free coups don't count. The game can end before this happens.

  def check_coup_and_military_ops(value)
    return if game.victory.reason

    expect "Military ops from the coup",
      free? ? 0 : value,
      effects.grep(Instructions::IncrementMilitaryOps).sum(&:amount)
  end

  ## Realignment, see 6.2

  def check_realignment(instruction)
    begin_free_operations if free?

    country = @board[instruction.country_name]

    check_target(country)

    @operations.spend(1, country)

    rule "realigned #{@operations.used.size} times, but only has " \
         "#{@operations.value(@operations.used)} points", !@operations.overspent?

    # The player rolls first.
    result   = rolls[0] + realignment_bonus(player, country)
    opposing = rolls[1] + realignment_bonus(player.opponent, country)

    loser   = result > opposing ? player.opponent : player
    removed = [(result - opposing).abs, country.influence(loser)].min

    expect "The realignment of #{country.name}",
      changes(country, loser => -removed),
      actual_changes
  end

  def realignment_bonus(side, country)
    bonus = @board.neighbors(country).count do |other|
      @board.controls?(side, other)
    end

    bonus += 1 if country.influence(side) > country.influence(side.opponent)
    bonus += 1 if country.adjacent_superpower == side
    bonus -= @events[side].count("IranContraScandal")
    bonus
  end

  ## The space race, see 6.4

  # The operations needed to reach each space, and the highest roll that does.

  SPACES = {
    1 => [2, 3],
    2 => [2, 4],
    3 => [2, 3],
    4 => [2, 4],
    5 => [3, 3],
    6 => [3, 4],
    7 => [3, 3],
    8 => [4, 2]
  }

  def spacing?(instruction)
    Instructions::PlayCard === instruction && instruction.card_action == SPACE
  end

  # What the player gains is up to the Scorekeeper.

  def check_space_race
    space = @space_race[player] + 1

    rule "has already reached the last space", SPACES.key?(space)

    operations, highest_roll = SPACES[space]

    rule "can't reach space #{space} with #{@operations.value} ops",
      @operations.value >= operations

    rule "has already had #{@attempts[player]} space race attempts",
      @attempts[player] < attempts_allowed

    rule "spaced a card, but its event still happened",
      effects.none? { |item| item.class.name.start_with?("Events::") }

    # We Will Bury You can end the game before the roll.
    return if rolls.empty? && game.victory.reason

    expect "The number of spaces advanced after rolling #{rolls.first}",
      rolls.first <= highest_roll ? 1 : 0,
      effects.grep(Instructions::AdvanceSpaceRace).sum(&:amount)
  end

  # Animal in Space, until the opponent reaches it as well.

  def attempts_allowed
    ahead = @space_race[player] >= 2 && @space_race[player.opponent] < 2

    ahead ? 2 : 1
  end

  ## Both coups and realignment

  # Tear Down This Wall can ignore DEFCON, but nothing else can be used in a region
  # that it rules out. See 8.1.5 and 6.3.5.

  def check_target(country)
    rule "has nothing to target in #{country.name}",
      country.influence(player.opponent) > 0

    rule "can't target #{country.name} at DEFCON #{@defcon}",
      free? || !ruled_out_by_defcon?(country)
  end

  def ruled_out_by_defcon?(country)
    @defcon <= 4 && country.in?(Europe) ||
      @defcon <= 3 && country.in?(Asia) ||
      @defcon <= 2 && country.in?(MiddleEast)
  end

  def changes(country, amounts)
    amounts.reject { |_, amount| amount.zero? }.
      to_h { |side, amount| ["#{side} in #{country.name}", amount] }
  end

  ## What the game did

  def rolls
    die.rolls.drop(@rolls_so_far)
  end

  # Everything that the move led to directly. The arbitrator is added to the
  # history once it's complete, so anything after that is something else.

  def effects
    history.drop(@history_so_far).
      take_while { |item| !item.equal?(@arbitrator) }
  end

  def actual_changes
    totals = Hash.new(0)

    effects.each do |item|
      case item
      when Instructions::AddInfluence
        totals["#{item.influence} in #{item.country_name}"] += item.amount
      when Instructions::RemoveInfluence
        totals["#{item.influence} in #{item.country_name}"] -= item.amount
      end
    end

    totals.reject { |_, amount| amount.zero? }.to_h
  end

  # Every instruction that the engine has carried out. Nothing in the game uses it.

  def history
    game.engine.instance_variable_get(:@history)
  end

  def start_of_round?
    Arbitrators::CardPlay === @arbitrator &&
      !(Events::CardEvents::GrainSalesToSoviets::DrawnCardPlay === @arbitrator) &&
      @arbitrator.previous_card.nil?
  end

  def players
    [US, USSR]
  end

end
