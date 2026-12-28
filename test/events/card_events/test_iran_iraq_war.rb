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

    def test_only_in_iran_or_iraq
      %w(Iran Iraq).each do |name|
        game = game_with_event("IranIraqWar")

        assert_move_rejected game, USSR, war("Israel")
        assert_move_accepted game, USSR, war(name)
      end
    end

    def war(country_name)
      Instructions::IranIraqWar.new(country_name: country_name)
    end

  end
end
