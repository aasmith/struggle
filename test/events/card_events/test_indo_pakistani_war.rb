require "helper"

module CardEventTests
  class IndoPakistaniWarTest < Struggle::Test

    def test_lost_on_three
      result = invade(Instructions::IndoPakistaniWar, "Pakistan", roll: 3)

      assert_war_loss "Pakistan", result, military_ops: 2
    end

    def test_won_on_four
      result = invade(Instructions::IndoPakistaniWar, "Pakistan", roll: 4)

      assert_war_victory "Pakistan", result, vp: 2, military_ops: 2
    end

  end
end
