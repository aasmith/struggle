require "helper"

# Bear Trap is the same event, but for the other player. It has more tests.

module CardEventTests
  class QuagmireTest < Struggle::Test

    def setup
      @game = Game.new(die: ProgrammedDie.new(4))
      put_in_effect @game, "Quagmire", by: USSR
    end

    def test_us_has_to_discard_a_card_to_escape
      start_action_round @game, US, holding: %w(DuckAndCover)

      assert_move_rejected @game, US, play_card(US, "DuckAndCover", INFLUENCE)
      assert_move_accepted @game, US, discard(US, "DuckAndCover")

      assert_nil @game.hint
      refute_includes @game.events_in_effect, "Quagmire"
    end

    def test_ussr_is_not_trapped
      start_action_round @game, USSR, holding: %w(Comecon)

      assert_move_accepted @game, USSR, play_card(USSR, "Comecon", INFLUENCE)
    end

    # Only affects the US in its own action rounds.
    def test_us_can_still_play_a_card_out_of_turn
      start_action_round @game, USSR, holding: %w(GrainSalesToSoviets Fidel)

      assert_move_accepted @game, USSR,
        play_card(USSR, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, play_card(US, "Fidel", INFLUENCE)
    end

  end
end
