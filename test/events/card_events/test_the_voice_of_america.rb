require "helper"

module CardEventTests
  class TheVoiceOfAmericaTest < Struggle::Test

    def setup
      @game = game_with_event("TheVoiceOfAmerica")
    end

    def test_us_removes_four_with_up_to_two_per_country
      add_ussr_influence "Cuba" => 3, "Iraq" => 1, "Vietnam" => 1, "Angola" => 1

      assert_move_rejected @game, US, remove_influence(USSR, "Cuba", 3)
      assert_move_accepted @game, US, remove_influence(USSR, "Cuba", 2)

      assert_move_accepted @game, US, remove_influence(USSR, "Iraq")
      assert_move_accepted @game, US, remove_influence(USSR, "Vietnam")

      assert_nil @game.hint
    end

    def test_not_in_europe
      add_ussr_influence "Cuba" => 1, "Poland" => 1, "Finland" => 1

      assert_move_rejected @game, US, remove_influence(USSR, "Poland")
      assert_move_rejected @game, US, remove_influence(USSR, "Finland")
    end

    def test_finishes_when_there_is_less_than_four_to_remove
      add_ussr_influence "Cuba" => 3

      assert_move_accepted @game, US, remove_influence(USSR, "Cuba", 2)

      assert_nil @game.hint, "Two is the limit for Cuba"
    end

    def add_ussr_influence(amounts)
      amounts.each do |name, amount|
        @game.countries.find(name).add_influence(USSR, amount)
      end
    end

  end
end
