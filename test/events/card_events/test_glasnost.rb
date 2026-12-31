require "helper"

module CardEventTests
  class GlasnostTest < Struggle::Test

    def setup
      @game = game_with_event("Glasnost")
      @game.defcon.set(3)
    end

    def test_ussr_gets_two_vp_and_improves_defcon
      assert_nil @game.hint, "There is no free move without The Reformer"

      assert_equal(-2, @game.victory_track.score)
      assert_equal 4, @game.defcon.value
    end

    def test_ussr_gets_a_free_move_when_the_reformer_is_in_effect
      @game.events_in_effect.add "TheReformer"

      assert_move_rejected @game, USSR, free_move(:coup)
      assert_move_accepted @game, USSR, free_move(:influence)

      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 4)

      assert_nil @game.hint
    end

    # There is somewhere to attempt a coup, but the card doesn't allow it.
    def test_free_move_can_be_a_realignment_but_not_a_coup
      @game.events_in_effect.add "TheReformer"
      @game.countries.find("Angola").add_influence(US, 1)

      assert_move_rejected @game, USSR, free_move(:coup)
      assert_move_accepted @game, USSR, free_move(:realignment)
    end

    def free_move(operation)
      Instructions::FreeMove.new(player: USSR, operation: operation)
    end

  end
end
