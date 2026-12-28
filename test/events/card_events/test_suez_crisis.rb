require "helper"

module CardEventTests
  class SuezCrisisTest < Struggle::Test

    def setup
      @game = game_with_event("SuezCrisis")
    end

    def test_ussr_removes_four_with_up_to_two_per_country
      add_us_influence "France" => 3, "United Kingdom" => 5, "Israel" => 1

      assert_move_rejected @game, USSR, remove_influence(US, "France", 3)
      assert_move_accepted @game, USSR, remove_influence(US, "France", 2)

      assert_move_accepted @game, USSR, remove_influence(US, "Israel")
      assert_move_accepted @game, USSR, remove_influence(US, "United Kingdom")

      assert_nil @game.hint
    end

    def test_only_in_france_israel_and_the_united_kingdom
      add_us_influence "France" => 1, "Italy" => 1

      assert_move_rejected @game, USSR, remove_influence(US, "Italy")
    end

    def test_finishes_when_there_is_less_than_four_to_remove
      add_us_influence "France" => 1, "United Kingdom" => 5

      assert_move_accepted @game, USSR, remove_influence(US, "France")
      assert_move_accepted @game, USSR,
        remove_influence(US, "United Kingdom", 2)

      assert_nil @game.hint, "Two is the limit for the United Kingdom"
    end

    def add_us_influence(amounts)
      amounts.each do |name, amount|
        @game.countries.find(name).add_influence(US, amount)
      end
    end

  end
end
