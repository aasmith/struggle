require "helper"

module CardEventTests
  class AnEvilEmpireTest < Struggle::Test

    def setup
      @game = game_with_event("AnEvilEmpire")
      @game.events_in_effect.add "FlowerPower"

      assert_nil @game.hint
    end

    def test_us_is_awarded_one_vp
      assert_equal 1, @game.victory_track.score
    end

    def test_cancels_flower_power
      refute_includes @game.events_in_effect, "FlowerPower"
    end

    def test_prevents_flower_power
      assert_event_prevented @game, USSR, "FlowerPower"
    end

  end
end
