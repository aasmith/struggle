require "helper"
require "struggle/command_line"

# What a player sees when they type "effects". See EffectsTest for the words.

class WhatIsInEffectTest < Struggle::Test

  def test_nothing
    assert_equal ["Nothing is in effect."], effects(Game.new)
  end

  def test_says_what_each_event_does
    game = Game.new
    put_in_effect game, "Nato", by: US
    put_in_effect game, "Containment", by: US
    put_in_effect game, "BearTrap", by: US

    assert_equal [
      "IN EFFECT",
      "NATO: The USSR can't attempt a coup or realignment in any country in Europe that " \
        "the US controls.",
      "Bear Trap: The USSR is trapped. In each action round it has to discard a card " \
        "worth 2 or more ops, and roll 1 to 4 to escape.",
      "THIS TURN",
      "Containment: US cards are worth 1 more op this turn, up to 4."
    ], effects(game)
  end

  # Only has the lists that aren't empty.
  def test_only_this_turn
    game = Game.new
    put_in_effect game, "Containment", by: US

    assert_equal ["THIS TURN", "Containment: US cards are worth 1 more op this turn, up to 4."],
      effects(game)
  end

  # It's for both of them, but that's still only one thing to know.
  def test_event_that_affects_both_players
    game = Game.new
    put_in_effect game, "LatinAmericanDeathSquads", by: US

    assert_equal 2, effects(game).size
  end

  # Each one makes their cards worth less.
  def test_same_event_twice_in_a_turn
    game = Game.new
    2.times { put_in_effect game, "RedScarePurge", by: US }
    put_in_effect game, "RedScarePurge", by: USSR

    assert_equal [
      "THIS TURN",
      "Red Scare/Purge: US cards are worth 1 less op this turn, but at least 1.",
      "Red Scare/Purge: USSR cards are worth 1 less op this turn, but at least 1.",
      "Red Scare/Purge: USSR cards are worth 1 less op this turn, but at least 1."
    ], effects(game)
  end

  def test_space_race_bonuses
    game = Game.new
    4.times { game.space_race.advance(USSR) }

    assert_equal [
      "SPACE RACE",
      "The USSR can make two attempts on the Space Race each turn.",
      "The USSR can see its opponent's headline before choosing its own."
    ], effects(game)

    put_in_effect game, "Nato", by: US
    put_in_effect game, "Containment", by: US

    assert_equal ["IN EFFECT", "SPACE RACE", "THIS TURN"],
      effects(game).grep(/\A[A-Z ]+\z/)

    # Nobody has either of them once the US gets there.
    4.times { game.space_race.advance(US) }

    refute_includes effects(game), "SPACE RACE"
  end

  def test_titles_stand_out
    game = Game.new
    put_in_effect game, "Nato", by: US

    assert_equal "\e[7mIN EFFECT\e[0m", effects(game, colour: true).first
  end

  def effects(game, colour: false)
    CommandLine::Effects.new(
      game, style: CommandLine::Style.new(enabled: colour)
    ).lines
  end

end
