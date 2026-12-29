require "helper"

module CardEventTests
  class MuslimRevolutionTest < Struggle::Test

    def setup
      @game = game_with_event("MuslimRevolution")
    end

    def test_removes_all_influence_from_two_countries
      add_us_influence "Iran" => 3, "Egypt" => 1, "Libya" => 2

      assert_move_rejected @game, USSR, remove_influence(US, "Iran", 2)
      assert_move_accepted @game, USSR, remove_influence(US, "Iran", 3)
      assert_move_accepted @game, USSR, remove_influence(US, "Libya", 2)

      assert_influence @game, "Egypt", us: 1
      assert_nil @game.hint, "Should only be able to choose two countries"
    end

    def test_not_in_other_countries
      add_us_influence "Iran" => 1, "Israel" => 1, "Lebanon" => 1

      assert_move_rejected @game, USSR, remove_influence(US, "Israel", 1)
      assert_move_rejected @game, USSR, remove_influence(US, "Lebanon", 1)
    end

    def test_finishes_when_the_us_is_only_in_one_country
      add_us_influence "Jordan" => 2

      assert_move_accepted @game, USSR, remove_influence(US, "Jordan", 2)

      assert_nil @game.hint
    end

    def add_us_influence(amounts)
      amounts.each do |name, amount|
        @game.countries.find(name).add_influence(US, amount)
      end
    end

  end
end
