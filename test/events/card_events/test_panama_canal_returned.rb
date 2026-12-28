require "helper"

module CardEventTests
  class PanamaCanalReturnedTest < Struggle::Test

    def test_adds_us_influence
      game = game_with_event("PanamaCanalReturned")

      assert_nil game.hint

      assert_influence game, "Panama",     us: 1
      assert_influence game, "Costa Rica", us: 1
      assert_influence game, "Venezuela",  us: 1
    end

  end
end
