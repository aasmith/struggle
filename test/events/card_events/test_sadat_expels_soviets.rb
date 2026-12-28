require "helper"

module CardEventTests
  class SadatExpelsSovietsTest < Struggle::Test

    def test_removes_ussr_influence_and_adds_us_influence
      game = game_with_event("SadatExpelsSoviets")
      game.countries.find("Egypt").add_influence(USSR, 3)

      assert_nil game.hint

      assert_influence game, "Egypt", us: 1, ussr: 0
    end

  end
end
