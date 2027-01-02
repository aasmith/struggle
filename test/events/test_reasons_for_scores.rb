require "helper"

# Scoring cards give the difference between what each player scores. The log has both of
# those, and what they are made of, as it's a lot to work out from the map.

class ReasonsForScoresTest < Struggle::Test

  def setup
    @game = Game.new
  end

  # North Korea is next to the USSR, so it's worth another point to the US.
  def test_region
    take_control @game, US, "North Korea"
    take_control @game, US, "Japan"
    take_control @game, US, "Malaysia"
    take_control @game, USSR, "Thailand"

    assert_scores "AsiaScoring",
      "US scores 10 in Asia: 7 for domination, 2 for battlegrounds (North Korea, " \
        "Japan), 1 for a country next to the USSR (North Korea).",
      "USSR scores 4 in Asia: 3 for presence, 1 for a battleground (Thailand).",
      "US is awarded 6 Victory Points."
  end

  def test_control_of_a_region
    ["Mexico", "Cuba", "Panama", "Haiti"].each do |country_name|
      take_control @game, USSR, country_name
    end

    assert_scores "CentralAmericaScoring",
      "US scores nothing in Central America.",
      "USSR scores 10 in Central America: 5 for control, 3 for battlegrounds (Mexico, " \
        "Cuba, Panama), 2 for countries next to the US (Mexico, Cuba).",
      "USSR is awarded 10 Victory Points."
  end

  def test_draw
    take_control @game, US,   "Chile"
    take_control @game, USSR, "Brazil"

    assert_scores "SouthAmericaScoring",
      "US scores 3 in South America: 2 for presence, 1 for a battleground (Chile).",
      "USSR scores 3 in South America: 2 for presence, 1 for a battleground (Brazil).",
      "Both sides draw in scoring South America"
  end

  # Taiwan counts as a battleground, and Pakistan doesn't count at all.
  def test_events_that_change_how_a_region_is_scored
    take_control @game, US,   "Taiwan"
    take_control @game, USSR, "Pakistan"
    take_control @game, USSR, "Burma"

    put_in_effect @game, "FormosanResolution", by: US
    put_in_effect @game, "ShuttleDiplomacy",   by: US

    lines = scores("AsiaScoring")

    assert_includes lines,
      "US scores 4 in Asia: 3 for presence, 1 for a battleground (Taiwan)."

    assert_includes lines, "USSR scores 3 in Asia: 3 for presence."
  end

  # It isn't worth any points, as it wins the game.
  def test_control_of_europe
    ["West Germany", "East Germany", "France", "Italy", "Poland", "Finland"].
      each { |country_name| take_control @game, USSR, country_name }

    assert_includes scores("EuropeScoring"),
      "USSR controls Europe and gets Automatic Victory"

    assert_empty @game.game_log.lines.grep(/scores/)
  end

  def test_southeast_asia
    take_control @game, US,   "Thailand"
    take_control @game, US,   "Philippines"
    take_control @game, USSR, "Vietnam"

    # Isn't in Southeast Asia.
    take_control @game, USSR, "India"

    assert_scores "SoutheastAsiaScoring",
      "US scores 3 in Southeast Asia: 1 for Philippines, 2 for Thailand.",
      "USSR scores 1 in Southeast Asia: 1 for Vietnam.",
      "US is awarded 2 Victory Points."
  end

  def test_draw_in_southeast_asia
    assert_scores "SoutheastAsiaScoring",
      "US scores nothing in Southeast Asia.",
      "USSR scores nothing in Southeast Asia.",
      "Both sides draw in scoring Southeast Asia"
  end

  ## Helpers

  def scores(card_ref)
    lines_from(@game) do
      play_event @game, card_ref
      @game.hint
    end.map(&:strip)
  end

  # Checks everything that the log says about scoring, apart from what happens to the card
  # afterwards.
  def assert_scores(card_ref, *lines)
    assert_equal lines, scores(card_ref).grep_v(/\AAdding card/)
  end

end
