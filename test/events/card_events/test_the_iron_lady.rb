require "helper"

module CardEventTests
  class TheIronLadyTest < Struggle::Test

    def setup
      @game = game_with_event("TheIronLady")
      @game.countries.find("United Kingdom").add_influence(USSR, 2)

      assert_nil @game.hint
    end

    def test_removes_ussr_influence_from_the_united_kingdom
      assert_influence @game, "United Kingdom", ussr: 0
    end

    def test_ussr_gets_influence_in_argentina
      assert_influence @game, "Argentina", ussr: 1
    end

    def test_us_is_awarded_one_vp
      assert_equal 1, @game.victory_track.score
    end

    def test_prevents_socialist_governments
      assert_event_prevented @game, USSR, "SocialistGovernments"
    end

  end
end
