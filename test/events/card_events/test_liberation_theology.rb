require "helper"

module CardEventTests
  class LiberationTheologyTest < Struggle::Test

    def setup
      @game = game_with_event("LiberationTheology")
    end

    def test_ussr_places_three_with_up_to_two_per_country
      assert_move_rejected @game, USSR, add_influence(USSR, "Cuba", 3)

      assert_move_accepted @game, USSR, add_influence(USSR, "Cuba", 2)
      assert_move_rejected @game, USSR, add_influence(USSR, "Cuba")

      assert_move_accepted @game, USSR, add_influence(USSR, "Haiti")

      assert_nil @game.hint
    end

    def test_only_in_central_america
      assert_move_rejected @game, USSR, add_influence(USSR, "Colombia")
    end

  end
end
