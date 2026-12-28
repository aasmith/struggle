require "helper"

module CardEventTests
  class IranIraqWarTest < Struggle::Test

    def test_lost_on_three
      result = invade(Instructions::IranIraqWar, "Iran", roll: 3)

      assert_war_loss "Iran", result, military_ops: 2
    end

    def test_won_on_four
      result = invade(Instructions::IranIraqWar, "Iran", roll: 4)

      assert_war_victory "Iran", result, vp: 2, military_ops: 2
    end

  end
end
