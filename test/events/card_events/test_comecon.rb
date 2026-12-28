require "helper"

module CardEventTests
  class ComeconTest < Struggle::Test

    def setup
      @game = game_with_event("Comecon")
    end

    def test_ussr_places_one_in_each_of_four_countries
      %w(Poland Hungary Austria Finland).each do |name|
        assert_move_accepted @game, USSR, add_influence(USSR, name)
      end

      assert_nil @game.hint
    end

    def test_only_one_per_country
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland")
      assert_move_rejected @game, USSR, add_influence(USSR, "Poland")
    end

    def test_only_in_eastern_europe
      assert_move_rejected @game, USSR, add_influence(USSR, "Italy")
    end

    def test_not_in_us_controlled_countries
      take_control(@game, US, "Poland")

      assert_move_rejected @game, USSR, add_influence(USSR, "Poland")
    end

    def test_finishes_when_there_are_fewer_than_four_countries
      take_control(@game, US, "Poland")

      %w(Austria Bulgaria Czechoslovakia Finland Hungary Romania).each do |name|
        take_control(@game, US, name)
      end

      ["East Germany", "Yugoslavia"].each do |name|
        assert_move_accepted @game, USSR, add_influence(USSR, name)
      end

      assert_nil @game.hint, "The US controls all of the other countries"
    end

  end
end
