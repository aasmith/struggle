require "helper"

class InstructionTests::HeadlinePhaseTest < Struggle::Test

  def setup
    @game = Game.new

    @game.engine.add_work_item Instructions::HeadlinePhase.new
  end

  def test_neither_headline_is_known_until_both_are_chosen
    headline USSR, "Comecon"

    assert_equal "<Headlines: US: none, USSR: chosen>", @game.headlines.inspect

    headline US, "Fidel"

    # Comecon is now being played.
    assert_equal "<Headlines: US: Fidel, USSR: none>", @game.headlines.inspect
  end

  # See 6.4.4 for Man in Earth Orbit, which is the fourth space.

  def test_ussr_reveals_first_when_only_the_us_has_reached_earth_orbit
    4.times { @game.space_race.advance(US) }

    headline USSR, "Comecon"

    assert_equal "<Headlines: US: none, USSR: Comecon>",
      @game.headlines.inspect

    headline US, "Fidel"

    play_comecon
    assert_phase_over
  end

  def test_us_reveals_first_when_only_the_ussr_has_reached_earth_orbit
    4.times { @game.space_race.advance(USSR) }

    headline US, "Fidel"

    assert_equal "<Headlines: US: Fidel, USSR: none>", @game.headlines.inspect

    headline USSR, "Comecon"

    play_comecon
    assert_phase_over
  end

  def test_neither_reveals_first_once_both_have_reached_earth_orbit
    4.times { @game.space_race.advance(USSR) }
    5.times { @game.space_race.advance(US) }

    headline USSR, "Comecon"

    assert_equal "<Headlines: US: none, USSR: chosen>", @game.headlines.inspect

    headline US, "Fidel"
  end

  # The order doesn't depend on whose event it is, or who chose first.
  def test_higher_card_is_played_first
    headline USSR, "Fidel"
    headline US,   "Comecon"

    assert_equal US, @game.phasing_player.player
    assert_influence @game, "Cuba"

    play_comecon

    assert_equal USSR, @game.phasing_player.player
    assert_influence @game, "Cuba", ussr: 3

    assert_phase_over
    assert_equal %w(Comecon Fidel), @game.removed.map(&:ref)
  end

  # Both cards are worth 4 ops, so the US goes first.
  def test_first_headline_can_allow_the_second
    prevent_nato

    headline USSR, "Nato"
    headline US,   "MarshallPlan"

    play_marshall_plan

    assert_includes @game.events_in_effect, "Nato"
    assert_phase_over
  end

  def test_prevented_headline_does_nothing
    prevent_nato

    headline USSR, "Fidel"
    headline US,   "Nato"

    refute_includes @game.events_in_effect, "Nato"
    assert_equal ["Nato"], @game.discards.map(&:ref)

    assert_influence @game, "Cuba", ussr: 3
    assert_phase_over
  end

  def test_player_loses_if_their_headline_sets_defcon_to_one
    @game.defcon.degrade(3)

    headline USSR, "Fidel"
    headline US,   "DuckAndCover"

    assert_equal USSR, @game.victory.winner

    # The other headline never happens.
    assert_nil @game.hint
    assert_influence @game, "Cuba"
  end

  # Five Year Plan discards a random card from the USSR hand.
  def test_headline_is_not_part_of_the_hand
    headline USSR, "Fidel"
    headline US,   "FiveYearPlan"

    assert_equal ["FiveYearPlan"], @game.discards.map(&:ref)

    assert_influence @game, "Cuba", ussr: 3
    assert_phase_over
  end

  # The board is as it was at the start of each headline, not the whole phase.
  def test_influence_from_the_first_headline_gives_access_in_the_second
    take_control @game, US, "South Korea"

    headline USSR, "SovietsShootDownKal007"
    headline US,   "MarshallPlan"

    play_marshall_plan

    assert_move_accepted @game, US, Instructions::FreeMove.new(
      player: US, operation: INFLUENCE
    )

    assert @game.original_countries.countries

    # Next to Greece
    assert_move_accepted @game, US, add_influence(US, "Bulgaria")
  end

  def assert_phase_over
    assert_nil @game.hint

    refute @game.headline_phase.active?
    assert_nil @game.original_countries.countries
  end

  def headline(player, card_ref)
    @game.hint

    assert @game.headline_phase.active?

    choose_headline @game, player, card_ref
  end

  # As happens when the game is set up.
  def prevent_nato
    @game.engine.add_work_item Instructions::PreventPlayOfEvent.new(
      card_ref: "Nato", reason: "Marshall Plan has not been played."
    )
  end

  def play_comecon
    %w(Poland Hungary Romania Bulgaria).each do |name|
      assert_move_accepted @game, USSR, add_influence(USSR, name)
    end
  end

  def play_marshall_plan
    ["Canada", "United Kingdom", "Norway", "France", "Italy", "Greece",
     "West Germany"].each do |name|
      assert_move_accepted @game, US, add_influence(US, name)
    end
  end

end
