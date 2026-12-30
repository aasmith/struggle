require "helper"

module CardEventTests
  class SolidarityTest < Struggle::Test

    def test_adds_us_influence_to_poland
      game = game_with_event("Solidarity")

      assert_nil game.hint

      assert_influence game, "Poland", us: 3
    end

    def test_prevented_before_john_paul_ii
      assert_event_prevented Game.new, US, "Solidarity"
    end

  end
end
