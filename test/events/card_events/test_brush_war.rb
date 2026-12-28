require "helper"

module CardEventTests
  class BrushWarTest < Struggle::Test

    def test_lost_on_two
      result = invade(Instructions::BrushWar, "Nicaragua", roll: 2)

      assert_war_loss "Nicaragua", result, military_ops: 3
    end

    def test_won_on_three
      result = invade(Instructions::BrushWar, "Nicaragua", roll: 3)

      assert_war_victory "Nicaragua", result, vp: 1, military_ops: 3
    end

  end
end
