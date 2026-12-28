require "helper"

module CardEventTests
  class SolidarityTest < Struggle::Test

    def setup
      @game = game_with_event("Solidarity")
    end

    def test_adds_us_influence_to_poland_after_john_paul_ii
      @game.events_in_effect.add "JohnPaulIiElectedPope"

      assert_nil @game.hint

      assert_influence @game, "Poland", us: 3
    end

    def test_nothing_happens_before_john_paul_ii
      assert_nil @game.hint

      assert_influence @game, "Poland", us: 0
    end

  end
end
