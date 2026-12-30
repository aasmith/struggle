require "helper"

module CardEventTests
  class WillyBrandtTest < Struggle::Test

    def setup
      @game = game_with_event("WillyBrandt")
    end

    def test_ussr_gets_influence_and_one_vp
      assert_nil @game.hint

      assert_influence @game, "West Germany", ussr: 1

      assert_equal(-1, @game.victory_track.score)
      assert_includes @game.events_in_effect, "WillyBrandt"
    end

  end
end
