require "helper"

module CardEventTests
  class TrumanDoctrineTest < Struggle::Test

    def setup
      @game = game_with_event("TrumanDoctrine")
    end

    def test_removes_all_influence_from_one_country
      add_ussr_influence "France" => 2, "Turkey" => 1

      assert_move_rejected @game, US, remove_influence(USSR, "France", 1)
      assert_move_accepted @game, US, remove_influence(USSR, "France", 2)

      assert_influence @game, "France"
      assert_nil @game.hint, "Should only be able to choose one country"
    end

    def test_only_the_us_can_remove_ussr_influence
      add_ussr_influence "France" => 1
      @game.countries.find("France").add_influence(US, 1)

      assert_move_rejected @game, US,   remove_influence(US,   "France", 1)
      assert_move_rejected @game, USSR, remove_influence(US,   "France", 1)
      assert_move_rejected @game, USSR, remove_influence(USSR, "France", 1)
      assert_move_rejected @game, US,   add_influence(USSR, "France", 1)
      assert_move_accepted @game, US,   remove_influence(USSR, "France", 1)
    end

    # See Ruling #1.
    def test_country_must_not_be_controlled_by_either_player
      add_ussr_influence "France" => 2, "Poland" => 3, "Italy" => 1
      take_control @game, US, "Italy"
      @game.countries.find("Italy").add_influence(US, 1)

      assert_move_rejected @game, US, remove_influence(USSR, "Poland", 3)
      assert_move_rejected @game, US, remove_influence(USSR, "Italy", 1)
    end

    def test_only_in_europe
      add_ussr_influence "France" => 2, "Iran" => 1

      assert_move_rejected @game, US, remove_influence(USSR, "Iran", 1)
    end

    def test_nothing_happens_when_there_is_nothing_to_remove
      add_ussr_influence "Poland" => 3

      assert_nil @game.hint
    end

    def add_ussr_influence(amounts)
      amounts.each do |name, amount|
        @game.countries.find(name).add_influence(USSR, amount)
      end
    end

  end
end
