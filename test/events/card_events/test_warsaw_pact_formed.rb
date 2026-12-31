require "helper"

module CardEventTests
  class WarsawPactFormedTest < Struggle::Test

    EASTERN_EUROPE = ["Poland", "Hungary", "Romania", "Bulgaria", "Finland"]

    def setup
      @game = game_with_event("WarsawPactFormed")

      EASTERN_EUROPE.each do |name|
        @game.countries.find(name).add_influence(US, 2)
      end
    end

    def test_ussr_can_remove_all_influence_from_four_countries
      assert_move_rejected @game, USSR, remove_influence(US, "Poland", 1)

      EASTERN_EUROPE.first(4).each do |name|
        assert_move_accepted @game, USSR, remove_influence(US, name, 2)
      end

      assert_influence @game, "Finland", us: 2
      assert_nil @game.hint, "Should only be able to choose four countries"
    end

    def test_ussr_can_add_five_influence_with_up_to_two_per_country
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 2)
      assert_move_rejected @game, USSR, add_influence(USSR, "Poland", 1)

      assert_move_accepted @game, USSR, add_influence(USSR, "Hungary", 2)
      assert_move_accepted @game, USSR, add_influence(USSR, "Romania", 1)

      assert_nil @game.hint, "Should only be able to add five"
    end

    def test_ussr_cannot_do_both
      assert_equal USSR, @game.hint.player
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 1)
      assert_move_rejected @game, USSR, remove_influence(US, "Hungary", 2)
    end

    def test_only_in_eastern_europe
      @game.countries.find("France").add_influence(US, 1)

      assert_move_rejected @game, USSR, remove_influence(US, "France", 1)
      assert_move_rejected @game, USSR, add_influence(USSR, "France", 1)
    end

    def test_ussr_has_to_choose
      assert_move_rejected @game, USSR, Instructions::Noop.new
    end

    def test_allows_nato
      EASTERN_EUROPE.first(4).each do |name|
        assert_move_accepted @game, USSR, remove_influence(US, name, 2)
      end

      assert_nil @game.hint
      assert_event_allowed @game, US, "Nato"
    end

  end
end
