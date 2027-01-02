require "helper"

# Both players can read the log, so it says what happened without giving away anything
# that only one of them should know.

class GameLogTest < Struggle::Test

  def test_says_what_happened_in_order
    game = game_with_event("DuckAndCover")

    assert_empty game.game_log.lines

    game.hint

    assert_equal(
      ["DEFCON goes from 5 to 4.",
       "The award is 5 minus DEFCON, and DEFCON is 4.",
       "  US is awarded 1 Victory Point.",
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

  ## What a player decides to do is written in the same words as they chose from.

  def test_playing_a_card
    game = Game.new
    start_action_round game, USSR, holding: %w(DuckAndCover)

    assert_says game, "USSR: Play Duck and Cover for influence (3 ops). The US event " \
                      "happens as well." do
      assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", INFLUENCE)
    end

    3.times do
      assert_move_accepted game, USSR, add_influence(USSR, "Finland")
    end

    assert_says game, "USSR: Play Duck and Cover for the event" do
      assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", EVENT)
    end
  end

  def test_playing_a_card_because_of_an_event
    game = game_with_event("UnIntervention")
    give_cards game, USSR, "DuckAndCover"

    assert_says game, "USSR: Play Duck and Cover for influence (3 ops)" do
      assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", INFLUENCE)
    end

    game = game_with_event("StarWars")
    game.space_race.advance(US)
    game.discards << game.cards.find_by_ref("Fidel")

    assert_says game, "  US: Play Fidel for the event" do
      assert_move_accepted game, US, play_card(US, "Fidel", EVENT)
    end
  end

  def test_passing
    game = Game.new
    start_action_round game, US

    assert_says game, "  US: Pass" do
      assert_move_accepted game, US, Instructions::Noop.new
    end

    game = game_with_event("AbmTreaty")

    assert_says game, "USSR: Don't use the operations" do
      assert_move_accepted game, USSR, Instructions::Noop.new
    end

    game = game_with_event("Blockade")

    assert_says game,
        "  US: Don't discard, and lose all US influence in West Germany" do
      assert_move_accepted game, US, Instructions::Noop.new
    end

    game = game_with_event("PuppetGovernments")

    assert_says game, "  US: Decline" do
      assert_move_accepted game, US, Instructions::Noop.new
    end
  end

  # The instruction already says that a card was discarded.
  def test_discarding_is_only_written_once
    game = Game.new(die: OneSidedDie.new(6))
    put_in_effect game, "BearTrap", by: US
    start_action_round game, USSR, holding: %w(Fidel)

    lines = lines_from(game) do
      assert_move_accepted game, USSR, discard(USSR, "Fidel")
    end

    assert_includes lines, "USSR discards a card from their hand"
    assert_empty lines.grep(/: Discard/)

    game = game_with_event("UnIntervention")
    give_cards game, USSR, "DuckAndCover"

    lines = lines_from(game) do
      assert_move_accepted game, USSR, discard(USSR, "DuckAndCover")
    end

    assert_includes lines, "USSR discards a card from their hand"
    assert_empty lines.grep(/: Discard/)
  end

  def test_trapped_player
    game = Game.new
    put_in_effect game, "BearTrap", by: US
    start_action_round game, USSR, holding: %w(AsiaScoring)

    assert_says game, "USSR: Play Asia Scoring for the event" do
      assert_move_accepted game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    start_action_round game, USSR

    assert_says game, "USSR: Pass" do
      assert_move_accepted game, USSR, Instructions::Noop.new
    end
  end

  def test_headline_is_a_secret
    game = Game.new
    game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

    lines = lines_from(game) { choose_headline game, USSR, "Fidel" }

    assert_equal ["USSR has chosen a headline"], lines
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

    assert_equal [
      "  US scores nothing in Asia.",
      "USSR scores nothing in Asia.",
      "Both sides draw in scoring Asia"
    ], lines
  end

  def assert_says(game, line, &block)
    assert_includes lines_from(game, &block), line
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
