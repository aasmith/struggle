require "helper"

module CardEventTests
  class VietnamRevoltsTest < Struggle::Test

    def setup
      @game = game_with_event("VietnamRevolts")

      assert_nil @game.hint
    end

    def test_adds_ussr_influence_to_vietnam
      assert_influence @game, "Vietnam", ussr: 2
    end

    def test_ussr_cards_are_worth_one_more_in_southeast_asia
      assert_equal 5, ops_value_in("Vietnam", @game, USSR, "MarshallPlan")
      assert_equal 4, ops_value_in("India",   @game, USSR, "MarshallPlan")

      assert_equal 4, ops_value_in("Vietnam", @game, US, "MarshallPlan")
    end

  end
end
