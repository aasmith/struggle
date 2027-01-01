require "helper"

# See MilitaryOpsTest for how the points are worked out.

class InstructionTests::CheckMilitaryOpsTest < Struggle::Test

  # Otherwise the points come from nowhere, as this happens once the turn is over.
  def test_log_says_what_the_points_are_for
    assert_equal [
      "DEFCON 5 requires 5 military ops. US has 0 (5 short), USSR has 2 (3 short).",
      "USSR is awarded 2 Victory Points."
    ], check(us: 0, ussr: 2, defcon: 5)

    assert_equal [
      "DEFCON 3 requires 3 military ops. US has 4, USSR has 2 (1 short).",
      "  US is awarded 1 Victory Points."
    ], check(us: 4, ussr: 2, defcon: 3)
  end

  # It's just as useful to know why nobody was given anything.
  def test_log_when_there_are_no_points
    assert_equal [
      "DEFCON 4 requires 4 military ops. US has 1 (3 short), USSR has 1 (3 short)."
    ], check(us: 1, ussr: 1, defcon: 4)

    assert_equal [
      "DEFCON 2 requires 2 military ops. US has 2, USSR has 3."
    ], check(us: 2, ussr: 3, defcon: 2)
  end

  def check(us:, ussr:, defcon:)
    game = Game.new
    game.defcon.set defcon
    game.military_ops.increment US,   us
    game.military_ops.increment USSR, ussr

    lines_from(game) do
      game.engine.add_work_item Instructions::CheckMilitaryOps.new
      game.hint
    end
  end

end
