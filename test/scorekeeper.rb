require "referee"

# Follows everything that the game does, and keeps its own tally of the score and
# everything that decides it. Works out what these should be worth:
#
#  * Reaching a space on the space race
#  * Scoring a region
#  * Military ops at the end of the turn
#
# As with the Referee, this is written from the rulebook, and doesn't use the game's
# own code for any of these rules. Points from other events are only added up, as
# those have their own tests.

class Scorekeeper

  Disagrees = Referee::Disagrees

  attr_reader :game

  def initialize(game)
    @game = game
  end

  # Starts again from the state of the game, so that a mistake is only noticed once.

  def before_move(arbitrator)
    @board      = Referee::Board.new(game.countries)
    @score      = game.victory_track.score
    @defcon     = game.defcon.value
    @military   = players.to_h { |p| [p, game.military_ops.value(p)] }
    @space_race = players.to_h { |p| [p, game.space_race.position(p)] }

    @in_effect      = game.events_in_effect.to_a
    @history_so_far = history.size

    check_start_of_turn if Arbitrators::HeadlineChoice === arbitrator
  end

  # The move isn't in the history, but everything that it led to is.

  def after_move(move)
    follow move.instruction, []

    items = history.drop(@history_so_far)

    items.each_with_index do |item, i|
      follow item, items.drop(i + 1)
    end

    check_tally
  end

  private

  def expect(what, expected, actual)
    return if expected == actual

    raise Disagrees, "#{what} should be #{expected.inspect}, " \
                     "not #{actual.inspect}"
  end

  # The +rest+ is what happened afterwards, starting with anything that the item led
  # to.

  def follow(item, rest)
    case item
    when Instructions::AddInfluence
      @board[item.country_name].add_influence(item.influence, item.amount)
    when Instructions::RemoveInfluence
      @board[item.country_name].remove_influence(item.influence, item.amount)

    when Instructions::ImproveDefcon
      @defcon = [@defcon + item.amount, 5].min
    when Instructions::DegradeDefcon
      @defcon -= 1
    when Instructions::SetDefcon
      @defcon = item.amount

    when Instructions::IncrementMilitaryOps
      @military[item.player] = [@military[item.player] + item.amount, 5].min
    when Instructions::ResetMilitaryOps
      @military = { US => 0, USSR => 0 }

    when Instructions::PlaceInEffect
      @in_effect |= [item.card_ref]
    when Instructions::CancelEffect
      @in_effect -= [item.card_ref]

    when Instructions::AwardVictoryPoints
      @score += item.player.us? ? item.amount : -item.amount

    when Instructions::AdvanceSpaceRace
      check_space_race(item, rest)
    when Instructions::ScoreRegion
      check_region(item.region_name, rest)
    when Events::CardEvents::SoutheastAsiaScoring
      check_southeast_asia(rest)
    when Instructions::CheckMilitaryOps
      check_military_ops(rest)
    when Instructions::BeginFinalScoring
      @final_scoring = true
    when Instructions::AwardChinaCardHolder
      expect "Points for The China Card", [game.china_card.holder, 1], award(rest)

    when Instructions::AdvanceTurn
      @defcon_last_turn = @defcon
    end
  end

  # The points are awarded straight after whatever they are for, or not at all.

  def award(rest)
    award = rest.first

    if Instructions::AwardVictoryPoints === award
      [award.player, award.amount]
    end
  end

  # Only the difference is awarded, when both players gain something.

  def difference(points)
    return if points[US] == points[USSR]

    [points.key(points.values.max), (points[US] - points[USSR]).abs]
  end

  # Nothing changed without an instruction to do so.

  def check_tally
    expect "The score",  @score,  game.victory_track.score
    expect "DEFCON",     @defcon, game.defcon.value

    players.each do |player|
      expect "Military ops for #{player}", @military[player],
        game.military_ops.value(player)

      expect "#{player} on the space race", @space_race[player],
        game.space_race.position(player)
    end

    game.countries.each do |country|
      tally = @board[country.name]

      next if players.all? { |p| country.influence(p) == tally.influence(p) }

      expect "Influence in #{country.name}",
        players.to_h { |p| [p, tally.influence(p)] },
        players.to_h { |p| [p, country.influence(p)] }
    end
  end

  ## The space race, see 6.4

  # What the first and second player to reach each space are awarded.

  SPACE_RACE_POINTS = {
    1 => [2, 1],
    3 => [2, 0],
    5 => [3, 1],
    7 => [4, 2],
    8 => [2, 0]
  }

  # An event can advance a player by more than one space. They are only awarded
  # points for the last one.

  def check_space_race(item, rest)
    player = item.player
    from   = @space_race[player]
    to     = [from + item.amount, 8].min

    @space_race[player] = to

    first, second = SPACE_RACE_POINTS.fetch(to, [0, 0])

    points = @space_race[player.opponent] < to ? first : second
    points = 0 if to == from

    expect "Points for #{player} reaching space #{to}",
      ([player, points] if points > 0), award(rest)
  end

  ## Scoring, see 10.1

  REGION_POINTS = {
    Europe         => { presence: 3, domination: 7 },
    Asia           => { presence: 3, domination: 7, control: 9 },
    MiddleEast     => { presence: 3, domination: 5, control: 7 },
    Africa         => { presence: 1, domination: 4, control: 6 },
    CentralAmerica => { presence: 1, domination: 3, control: 5 },
    SouthAmerica   => { presence: 2, domination: 5, control: 6 }
  }

  def check_region(name, rest)
    countries  = @board.countries.select { |country| country.in?(name) }
    controlled = players.to_h do |player|
      [player, countries.select { |c| @board.controls?(player, c) }]
    end

    battlegrounds = countries.select(&:battleground?)
    battlegrounds |= formosan_resolution(controlled)

    controlled[USSR] -= shuttle_diplomacy(name, controlled, battlegrounds)

    levels = players.to_h do |player|
      [player, level(player, controlled, battlegrounds)]
    end

    # Control of Europe wins the game, instead of being worth any points.
    if name == Europe && levels.value?(:control)
      expect "The winner after scoring Europe", levels.key(:control),
        rest.grep(Instructions::DeclareWinner).first&.player

      return
    end

    points = players.to_h do |player|
      own = controlled[player]

      [
        player,
        REGION_POINTS.fetch(name).fetch(levels[player], 0) +
          (own & battlegrounds).size +
          own.count { |c| c.adjacent_superpower == player.opponent }
      ]
    end

    expect "Points for scoring #{name}", difference(points), award(rest)
  end

  # Both domination and control need more countries than the opponent. Domination
  # also needs more battlegrounds, and at least one country of each kind.

  def level(player, controlled, battlegrounds)
    own    = controlled[player]
    others = controlled[player.opponent]

    return :none if own.empty?
    return :presence unless own.size > others.size

    own_battlegrounds = own & battlegrounds

    if battlegrounds.any? && own_battlegrounds.size == battlegrounds.size
      :control
    elsif own_battlegrounds.size > (others & battlegrounds).size &&
          own_battlegrounds.size < own.size
      :domination
    else
      :presence
    end
  end

  # Taiwan is a battleground while the US controls it.

  def formosan_resolution(controlled)
    return [] unless @in_effect.include?("FormosanResolution")

    controlled[US].select { |country| country.name == "Taiwan" }
  end

  # Takes a battleground away from the USSR, but not in final scoring. The US would
  # choose one that is next to it, as it's worth more.

  def shuttle_diplomacy(name, controlled, battlegrounds)
    return [] unless @in_effect.include?("ShuttleDiplomacy")
    return [] unless [Asia, MiddleEast].include?(name) && !@final_scoring

    (controlled[USSR] & battlegrounds).
      max_by(1) { |country| country.adjacent_superpower == US ? 1 : 0 }
  end

  # Thailand is worth two, and the others one each.

  def check_southeast_asia(rest)
    points = players.to_h do |player|
      own = @board.countries.select do |country|
        country.in?(SoutheastAsia) && @board.controls?(player, country)
      end

      [player, own.size + own.count { |country| country.name == "Thailand" }]
    end

    # The game works out the difference first.
    expect "Points for scoring Southeast Asia", difference(points),
      award(rest.drop(1))
  end

  ## The end of the turn

  # Each player gives their opponent a point for every military op that they are
  # short of DEFCON.

  def check_military_ops(rest)
    points = players.to_h do |player|
      [player, [@defcon - @military[player.opponent], 0].max]
    end

    expect "Points for military ops", difference(points), award(rest)
  end

  # DEFCON improves by one between turns.

  def check_start_of_turn
    return unless @defcon_last_turn

    expect "DEFCON at the start of the turn", [@defcon_last_turn + 1, 5].min,
      @defcon

    @defcon_last_turn = nil
  end

  def history
    game.engine.instance_variable_get(:@history)
  end

  def players
    [US, USSR]
  end

end
