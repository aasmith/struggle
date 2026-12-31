require "helper"

# Both players can read the log, so it says what happened without giving away anything
# that only one of them should know.

class GameLogTest < Struggle::Test

  def test_says_what_happened_in_order
    game = game_with_event("DuckAndCover")

    assert_empty game.game_log.lines

    game.hint

    assert_equal(
      ["  US is awarded 1 Victory Points.",
       "Adding card Duck and Cover to the 'discards' pile."],
      game.game_log.lines
    )
  end

  def test_every_game_has_its_own
    first, second = 2.times.map { game_with_event("DuckAndCover") }

    first.hint

    refute_empty first.game_log.lines
    assert_empty second.game_log.lines
  end

  def test_can_only_be_read
    game = game_with_event("DuckAndCover")
    game.hint

    assert_raises(FrozenError) { game.game_log.lines << "The US wins!" }
  end

  # NATO can't be played yet. Saying so would tell the USSR that the US is holding it.
  def test_says_nothing_about_a_move_that_is_not_made
    game = Game.new
    start_action_round game, US, holding: %w(Nato)
    game.hint

    before = game.game_log.lines
    nato   = Move.new(player: US, instruction: play_card(US, "Nato", EVENT))

    refute game.hint.accepts?(nato)
    assert_move_rejected game, US, nato.instruction

    assert_equal before, game.game_log.lines
  end

  ## Events that are in effect also say when they make a difference.

  def test_flower_power
    game = Game.new
    put_in_effect game, "CampDavidAccords", by: US
    put_in_effect game, "FlowerPower",      by: USSR

    assert_says game, "Brush War is a war card, so Flower Power applies." do
      play game, US, "BrushWar", INFLUENCE
    end

    assert_says game, "The event of Arab-Israeli War is cancelled, so Flower Power " \
                      "does not apply." do
      play game, US, "ArabIsraeliWar", INFLUENCE
    end
  end

  def test_u2_incident
    game = Game.new
    put_in_effect game, "U2Incident", by: USSR

    assert_says game,
        "UN Intervention was played in the same turn as U2 Incident." do
      play game, US, "UnIntervention", EVENT, holding: "Fidel"
    end
  end

  def test_we_will_bury_you
    game = Game.new
    put_in_effect game, "WeWillBuryYou", by: USSR

    assert_says game, "UN Intervention stops We Will Bury You." do
      play game, US, "UnIntervention", EVENT, holding: "Fidel"
    end

    game = Game.new
    put_in_effect game, "WeWillBuryYou", by: USSR

    assert_says game,
        "UN Intervention was not played, so We Will Bury You applies." do
      play game, US, "DuckAndCover", INFLUENCE
    end
  end

  def test_events_that_change_how_a_region_is_scored
    game = Game.new
    put_in_effect game, "FormosanResolution", by: US
    put_in_effect game, "ShuttleDiplomacy",   by: US

    take_control game, US,   "Taiwan"
    take_control game, USSR, "Pakistan"

    lines = lines_from(game) { score_asia game }

    assert_includes lines, "Taiwan is scored as a battleground."
    assert_includes lines, "Pakistan is not counted for the USSR."
  end

  # The US doesn't control Taiwan.
  def test_event_that_makes_no_difference_to_scoring
    game = Game.new
    put_in_effect game, "FormosanResolution", by: US

    lines = lines_from(game) { score_asia game }

    assert_equal ["Both sides draw in scoring Asia"], lines
  end

  def assert_says(game, line, &block)
    assert_includes lines_from(game, &block), line
  end

  # What is added to the log during the block?
  def lines_from(game)
    before = game.game_log.lines.size

    yield

    game.game_log.lines.drop(before)
  end

  # Only makes the first move of the action round.
  def play(game, player, card_ref, card_action, holding: [])
    start_action_round game, player, holding: [card_ref, *holding]

    assert_move_accepted game, player, play_card(player, card_ref, card_action)
  end

  def score_asia(game)
    game.engine.add_work_item Instructions::ScoreRegion.new(region_name: Asia)
    game.hint
  end

end
