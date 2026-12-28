require "helper"

module CardEventTests
  class OasFoundedTest < Struggle::Test

    def setup
      @game = game_with_event("OasFounded")
    end

    def test_us_places_two_in_one_country
      assert_move_accepted @game, US, add_influence(US, "Chile", 2)

      assert_nil @game.hint
    end

    def test_us_places_two_in_different_countries
      assert_move_accepted @game, US, add_influence(US, "Chile")
      assert_move_accepted @game, US, add_influence(US, "Panama")

      assert_nil @game.hint
    end

    def test_only_in_central_and_south_america
      assert_move_rejected @game, US, add_influence(US, "Kenya")
    end

  end
end
