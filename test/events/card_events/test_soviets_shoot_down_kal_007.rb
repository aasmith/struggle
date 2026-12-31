require "helper"

module CardEventTests
  class SovietsShootDownKal007Test < Struggle::Test

    def setup
      @game = game_with_event("SovietsShootDownKal007")
    end

    def test_us_gets_two_vp_and_defcon_is_degraded
      assert_nil @game.hint, "There is no free move without South Korea"

      assert_equal 2, @game.victory_track.score
      assert_equal 4, @game.defcon.value
    end

    def test_us_gets_a_free_move_if_they_control_south_korea
      take_control(@game, US, "South Korea")

      assert_move_rejected @game, US, free_move(:coup)
      assert_move_accepted @game, US, free_move(:influence)

      assert_move_accepted @game, US, add_influence(US, "Japan", 4)

      assert_nil @game.hint
    end

    # There is somewhere to attempt a coup, but the card doesn't allow it.
    def test_free_move_can_be_a_realignment_but_not_a_coup
      take_control(@game, US, "South Korea")
      @game.countries.find("Angola").add_influence(USSR, 1)

      assert_move_rejected @game, US, free_move(:coup)
      assert_move_accepted @game, US, free_move(:realignment)
    end

    def test_no_free_move_if_ussr_controls_south_korea
      take_control(@game, USSR, "South Korea")

      assert_nil @game.hint
    end

    def free_move(operation)
      Instructions::FreeMove.new(player: US, operation: operation)
    end

  end
end
