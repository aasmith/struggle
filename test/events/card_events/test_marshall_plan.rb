require "helper"

module CardEventTests
  class MarshallPlanTest < Struggle::Test

    SEVEN_COUNTRIES = %w(Austria Benelux Canada Denmark France Greece Italy)

    def setup
      @game = game_with_event("MarshallPlan")
    end

    def test_us_places_one_in_each_of_seven_countries
      place_in_seven_countries

      assert_nil @game.hint
    end

    def test_only_one_per_country
      assert_move_accepted @game, US, add_influence(US, "Italy")
      assert_move_rejected @game, US, add_influence(US, "Italy")
    end

    def test_only_in_western_europe
      assert_move_rejected @game, US, add_influence(US, "Poland")
    end

    def test_not_in_ussr_controlled_countries
      take_control(@game, USSR, "Italy")

      assert_move_rejected @game, US, add_influence(US, "Italy")
    end

    def test_allows_nato
      place_in_seven_countries

      assert_nil @game.hint
      assert_event_allowed @game, US, "Nato"
    end

    def place_in_seven_countries
      SEVEN_COUNTRIES.each do |name|
        assert_move_accepted @game, US, add_influence(US, name)
      end
    end

  end
end
