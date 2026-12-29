require "helper"

module CardEventTests
  class ContainmentTest < Struggle::Test

    def setup
      @game = game_with_event("Containment")

      assert_nil @game.hint
    end

    def test_us_cards_are_worth_one_more
      assert_equal 3, ops_value(@game, US, "Fidel")
      assert_equal 3, ops_value(@game, USSR, "DuckAndCover")
    end

    def test_us_cards_are_limited_to_four
      assert_equal 4, ops_value(@game, US, "MarshallPlan")
    end

  end
end
