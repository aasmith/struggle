require "helper"
require "scorekeeper"

# The scorekeeper has to notice when the game awards the wrong points. It follows
# the engine's history, so these give it one where something went wrong. Random games
# are what show that it agrees with the real one. See RandomPlayTest.

class ScorekeeperTest < Struggle::Test

  I = Instructions

  def setup
    @game = Game.new
    @scorekeeper = Scorekeeper.new(@game)
  end

  ## The space race

  def test_space_race
    assert_agrees advance(US, 1)   # 2 for the first to reach it
    assert_agrees advance(USSR, 1) # 1 for the second
    assert_agrees advance(US, 2)   # 2 for the third space, but nothing for the second

    assert_equal 3, @game.victory_track.score
  end

  def test_space_race_with_the_wrong_points
    assert_disagrees "Points for US reaching space 1 should be [US, 2], " \
                     "not [US, 1]", advance(US, 1), award(US, 1)
  end

  def test_space_race_points_for_a_space_on_the_way
    assert_disagrees "Points for US reaching space 2 should be nil, " \
                     "not [US, 2]", advance(US, 2), award(US, 2)
  end

  ## Scoring

  # The US controls a battleground, and the USSR controls two other countries.
  def test_scoring_regions
    REGIONS.each do |region_name|
      battlegrounds, others = countries_in(region_name).partition(&:battleground?)

      control US,   battlegrounds.first
      control USSR, *others.last(2)

      assert_agrees I::ScoreRegion.new(region_name: region_name)
    end
  end

  def test_scoring_controlled_regions
    (REGIONS - [Europe]).each do |region_name|
      @game = Game.new
      @scorekeeper = Scorekeeper.new(@game)

      control USSR, *countries_in(region_name)

      assert_agrees I::ScoreRegion.new(region_name: region_name)
    end
  end

  def test_scoring_with_the_wrong_points
    control US, country("Kenya")

    assert_disagrees "Points for scoring Africa should be [US, 1], " \
                     "not [US, 4]", score(Africa), award(US, 4)
  end

  def test_scoring_without_any_points
    control US, country("Kenya")

    assert_disagrees "Points for scoring Africa should be [US, 1], not nil",
      score(Africa)
  end

  # Domination needs a country that isn't a battleground.
  def test_scoring_domination_with_only_battlegrounds
    control USSR, country("Nigeria"), country("Angola")

    assert_disagrees "Points for scoring Africa should be [USSR, 3], " \
                     "not [USSR, 6]", score(Africa), award(USSR, 6)
  end

  def test_control_of_europe_wins
    control US, *countries_in(Europe)

    assert_agrees I::ScoreRegion.new(region_name: Europe)
    assert_equal US, @game.victory.winner
  end

  def test_control_of_europe_that_does_not_win
    control US, *countries_in(Europe)

    assert_disagrees "The winner after scoring Europe should be US, not nil",
      score(Europe), award(US, 7)
  end

  def test_formosan_resolution
    put_in_effect @game, "FormosanResolution", by: US
    control US, country("Taiwan")

    assert_agrees I::ScoreRegion.new(region_name: Asia)

    assert_disagrees "Points for scoring Asia should be [US, 4], not [US, 3]",
      score(Asia), award(US, 3)
  end

  def test_shuttle_diplomacy
    put_in_effect @game, "ShuttleDiplomacy", by: US
    control USSR, country("Iran"), country("Lebanon")

    assert_disagrees "Points for scoring Middle East should be [USSR, 3], " \
                     "not [USSR, 6]", score(MiddleEast), award(USSR, 6)

    assert_agrees I::ScoreRegion.new(region_name: MiddleEast)
  end

  def test_southeast_asia
    control US, country("Thailand")
    control USSR, country("Vietnam")

    assert_agrees @game.events.find("SoutheastAsiaScoring")
    assert_equal 1, @game.victory_track.score
  end

  def test_southeast_asia_with_the_wrong_points
    control US, country("Thailand")

    net = I::AwardNetVictoryPoints.new(players: [US, USSR], amounts: [1, 0])

    assert_disagrees "Points for scoring Southeast Asia should be [US, 2], " \
                     "not [US, 1]",
      @game.events.find("SoutheastAsiaScoring"), net, award(US, 1)
  end

  ## The end of the turn

  # At DEFCON 5, the US is short by 2 and the USSR by 5.
  def test_military_ops
    @game.military_ops.increment(US, 3)

    assert_agrees I::CheckMilitaryOps.new
    assert_equal 3, @game.victory_track.score
  end

  def test_military_ops_with_the_wrong_points
    @game.military_ops.increment(US, 3)

    assert_disagrees "Points for military ops should be [US, 3], not [US, 5]",
      I::CheckMilitaryOps.new, award(US, 5)
  end

  def test_defcon_improves_between_turns
    @game.defcon.set(3)
    @game.turn.start

    assert_agrees I::AdvanceTurn.new, I::ImproveDefcon.new(amount: 1)

    @scorekeeper.before_move Arbitrators::HeadlineChoice.new(player: USSR)

    assert_equal 4, @game.defcon.value
  end

  def test_defcon_that_does_not_improve_between_turns
    @game.defcon.set(3)
    @game.turn.start

    assert_agrees I::AdvanceTurn.new

    error = assert_raises(Scorekeeper::Disagrees) do
      @scorekeeper.before_move Arbitrators::HeadlineChoice.new(player: USSR)
    end

    assert_equal "DEFCON at the start of the turn should be 4, not 3",
      error.message
  end

  ## Changes that don't come from an instruction

  def test_unexplained_changes
    {
      "The score should be 0, not 1" =>
        -> { @game.victory_track.award(US, 1) },

      "DEFCON should be 5, not 4" =>
        -> { @game.defcon.degrade(1) },

      "Military ops for US should be 0, not 2" =>
        -> { @game.military_ops.increment(US, 2) },

      "USSR on the space race should be 0, not 1" =>
        -> { @game.space_race.advance(USSR) },

      "Influence in Cuba should be #{{ US => 0, USSR => 0 }}, " \
      "not #{{ US => 0, USSR => 3 }}" =>
        -> { country("Cuba").add_influence(USSR, 3) }

    }.each do |message, change|
      @game = Game.new
      @scorekeeper = Scorekeeper.new(@game)

      assert_disagrees(message, &change)
    end
  end

  # The game really does all of these.
  def assert_agrees(*instructions)
    @scorekeeper.before_move(nil)

    @game.engine.add_work_item(*instructions)
    assert_nil @game.hint

    @scorekeeper.after_move(pass)
  end

  # These are only added to the history.
  def assert_disagrees(message, *instructions)
    @scorekeeper.before_move(nil)

    @game.engine.instance_variable_get(:@history).concat(instructions)
    yield if block_given?

    error = assert_raises(Scorekeeper::Disagrees) do
      @scorekeeper.after_move(pass)
    end

    assert_equal message, error.message
  end

  def pass
    Move.new(player: USSR, instruction: I::Noop.new)
  end

  def advance(player, amount)
    I::AdvanceSpaceRace.new(player: player, amount: amount)
  end

  def award(player, amount)
    I::AwardVictoryPoints.new(player: player, amount: amount)
  end

  def score(region_name)
    I::ScoreRegion.new(region_name: region_name)
  end

  def country(name)
    @game.countries.find(name)
  end

  def countries_in(region_name)
    @game.countries.select { |country| country.in?(region_name) }
  end

  def control(player, *countries)
    countries.each { |country| take_control(@game, player, country.name) }
  end

end
