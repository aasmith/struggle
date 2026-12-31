require "helper"

module CardEventTests
  class SouthAfricanUnrestTest < Struggle::Test

    def setup
      @game = game_with_event("SouthAfricanUnrest")
    end

    def test_ussr_places_two_in_south_africa
      assert_move_accepted @game, USSR, add_influence(USSR, "South Africa")

      assert_nil @game.hint

      assert_equal 2, @game.countries.find("South Africa").influence(USSR)
    end

    def test_ussr_places_one_in_south_africa_and_two_in_neighbors
      assert_move_accepted @game, USSR, add_influence(USSR, "Angola")
      assert_move_accepted @game, USSR, add_influence(USSR, "Botswana")

      assert_nil @game.hint

      assert_equal 1, @game.countries.find("South Africa").influence(USSR)
    end

    def test_both_can_go_in_the_same_neighbor
      assert_move_accepted @game, USSR, add_influence(USSR, "Angola", 2)

      assert_nil @game.hint
    end

    def test_only_in_south_africa_and_its_neighbors
      assert_move_rejected @game, USSR, add_influence(USSR, "Zaire")
    end

    def test_cannot_change_to_south_africa_after_placing_in_a_neighbor
      assert_move_accepted @game, USSR, add_influence(USSR, "Angola")
      assert_move_rejected @game, USSR, add_influence(USSR, "South Africa")
    end

    def test_cannot_decline
      assert_equal USSR, @game.hint.player
      assert_move_rejected @game, USSR, Instructions::Noop.new
    end

  end
end
