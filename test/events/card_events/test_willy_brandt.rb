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

    def test_nothing_happens_after_tear_down_this_wall
      @game.events_in_effect.add "TearDownThisWall"

      assert_nil @game.hint

      assert_influence @game, "West Germany", ussr: 0

      assert_equal 0, @game.victory_track.score
      refute_includes @game.events_in_effect, "WillyBrandt"
    end

  end
end
