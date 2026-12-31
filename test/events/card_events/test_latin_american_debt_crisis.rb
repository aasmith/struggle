require "helper"

# The discard works in the same way as it does for Blockade, which has more tests.

module CardEventTests
  class LatinAmericanDebtCrisisTest < Struggle::Test

    def setup
      @game = game_with_event("LatinAmericanDebtCrisis")
      give_cards @game, US, "DuckAndCover", "Fidel"
    end

    def test_us_can_discard_a_card_to_prevent_it
      add_ussr_influence "Chile" => 2

      assert_move_rejected @game, US, discard(US, "Fidel")
      assert_move_accepted @game, US, discard(US, "DuckAndCover")

      assert_nil @game.hint
      assert_influence @game, "Chile", ussr: 2
    end

    def test_ussr_doubles_its_influence_in_two_countries_otherwise
      add_ussr_influence "Chile" => 2, "Peru" => 3, "Brazil" => 1
      @game.countries.find("Peru").add_influence(US, 1)

      assert_move_accepted @game, US,   Instructions::Noop.new
      assert_move_accepted @game, USSR, add_influence(USSR, "Chile", 2)
      assert_move_accepted @game, USSR, add_influence(USSR, "Peru",  3)

      assert_nil @game.hint, "Should only be able to choose two countries"

      assert_influence @game, "Chile",  ussr: 4
      assert_influence @game, "Peru",   ussr: 6, us: 1
      assert_influence @game, "Brazil", ussr: 1
    end

    def test_influence_has_to_be_doubled_once_for_each_country
      add_ussr_influence "Chile" => 2, "Peru" => 3

      assert_move_accepted @game, US,   Instructions::Noop.new
      assert_move_rejected @game, USSR, add_influence(USSR, "Chile", 1)
      assert_move_rejected @game, USSR, add_influence(USSR, "Chile", 3)
      assert_move_accepted @game, USSR, add_influence(USSR, "Chile", 2)
      assert_move_rejected @game, USSR, add_influence(USSR, "Chile", 4)
    end

    def test_only_the_ussr_can_double_its_own_influence
      add_ussr_influence "Chile" => 2
      @game.countries.find("Chile").add_influence(US, 2)

      assert_move_accepted @game, US, Instructions::Noop.new

      assert_move_rejected @game, US,   add_influence(USSR, "Chile", 2)
      assert_move_rejected @game, US,   add_influence(US,   "Chile", 2)
      assert_move_rejected @game, USSR, add_influence(US,   "Chile", 2)
      assert_move_rejected @game, USSR, remove_influence(USSR, "Chile", 2)
      assert_move_accepted @game, USSR, add_influence(USSR, "Chile", 2)
    end

    def test_only_in_south_american_countries_with_ussr_influence
      add_ussr_influence "Chile" => 2, "Cuba" => 3

      assert_move_accepted @game, US,   Instructions::Noop.new
      assert_move_rejected @game, USSR, add_influence(USSR, "Cuba", 3)
      assert_move_rejected @game, USSR, add_influence(USSR, "Peru", 0)
    end

    def test_only_one_country_when_there_are_no_others
      add_ussr_influence "Chile" => 2

      assert_move_accepted @game, US,   Instructions::Noop.new
      assert_move_accepted @game, USSR, add_influence(USSR, "Chile", 2)

      assert_nil @game.hint
    end

    def test_nothing_to_double
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint
    end

    def add_ussr_influence(amounts)
      amounts.each do |country_name, amount|
        @game.countries.find(country_name).add_influence(USSR, amount)
      end
    end

  end
end
