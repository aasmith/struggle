require "helper"

module CardEventTests
  class BrezhnevDoctrineTest < Struggle::Test

    def setup
      @game = game_with_event("BrezhnevDoctrine")

      assert_nil @game.hint
    end

    def test_ussr_cards_are_worth_one_more
      assert_equal 3, ops_value(@game, USSR, "Fidel")
      assert_equal 3, ops_value(@game, US, "DuckAndCover")
    end

    def test_ussr_cards_are_limited_to_four
      assert_equal 4, ops_value(@game, USSR, "MarshallPlan")
    end

  end
end
