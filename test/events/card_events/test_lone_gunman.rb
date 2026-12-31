require "helper"

# CIA Created is the same event, but for the other player. It has more tests.

module CardEventTests
  class LoneGunmanTest < Struggle::Test

    def setup
      @game = game_with_event("LoneGunman")
    end

    def test_us_hand_is_revealed_first
      give_cards @game, US,   "DuckAndCover"
      give_cards @game, USSR, "Fidel", "Comecon"

      assert_equal(
        ["  US reveals their hand: Duck and Cover"],
        lines_from(@game) { @game.hint }
      )
    end

    def test_ussr_gets_a_free_move_worth_one_op
      assert_move_accepted @game, USSR, Instructions::FreeMove.new(
        player: USSR, operation: :influence
      )

      assert_move_rejected @game, USSR, add_influence(USSR, "Finland", 2)
      assert_move_accepted @game, USSR, add_influence(USSR, "Finland", 1)

      assert_nil @game.hint
    end

  end
end
