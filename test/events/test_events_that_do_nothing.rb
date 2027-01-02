require "helper"

# Some events only do something if the board is right for it. The log says why they didn't,
# or it would look as if the event had been forgotten.

class EventsThatDoNothingTest < Struggle::Test

  def test_arms_race
    game = Game.new
    game.military_ops.increment US,   2
    game.military_ops.increment USSR, 2

    assert_log game, "ArmsRace",
      "The US doesn't have more military ops than the USSR (2 to 2).", player: US

    assert_log game, "ArmsRace",
      "The USSR doesn't have more military ops than the US (2 to 2).", player: USSR

    game.military_ops.increment US, 1

    refute_log game, "ArmsRace", "doesn't have more", player: US
  end

  def test_kitchen_debates
    game = Game.new

    assert_log game, "KitchenDebates",
      "The US doesn't control more battlegrounds than the USSR (0 to 0)."

    take_control game, US, "Cuba"

    refute_log game, "KitchenDebates", "doesn't control more"
  end

  def test_one_small_step
    game = Game.new

    assert_log game, "OneSmallStep", "The US isn't behind in the space race.", player: US

    game.space_race.advance USSR

    assert_log game, "OneSmallStep", "The USSR isn't behind in the space race.",
      player: USSR

    refute_log game, "OneSmallStep", "isn't behind", player: US
  end

  def test_opec
    game = Game.new

    assert_log game, "Opec", "The USSR doesn't control any of the OPEC countries."

    take_control game, USSR, "Iran"

    refute_log game, "Opec", "doesn't control any"
  end

  # It's only worth a point to the US if the USSR has to play it.
  def test_defectors
    game = Game.new
    line = "Defectors only gives the US a point in a USSR action round."

    game.phasing_player.player = US
    assert_log game, "Defectors", line

    game.phasing_player.player = USSR
    refute_log game, "Defectors", line
  end

  def assert_log(game, card_ref, line, **args)
    assert_includes lines_from_event(game, card_ref, **args), line
  end

  def refute_log(game, card_ref, text, **args)
    assert_empty lines_from_event(game, card_ref, **args).grep(/#{Regexp.escape(text)}/)
  end

  def lines_from_event(game, card_ref, **args)
    lines_from(game) do
      play_event game, card_ref, **args
      game.hint
    end
  end

end
