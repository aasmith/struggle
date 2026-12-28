require "helper"

module CardEventTests
  class CampDavidAccordsTest < Struggle::Test

    def setup
      @game = game_with_event("CampDavidAccords")

      assert_nil @game.hint
    end

    def test_us_gets_influence_and_one_vp
      assert_influence @game, "Israel", us: 1
      assert_influence @game, "Jordan", us: 1
      assert_influence @game, "Egypt",  us: 1

      assert_equal 1, @game.victory_track.score
    end

    def test_prevents_arab_israeli_war
      assert_event_prevented @game, USSR, "ArabIsraeliWar"
    end

  end
end
