require "helper"

module CardEventTests
  class AllendeTest < Struggle::Test

    def test_adds_ussr_influence_to_chile
      game = game_with_event("Allende")

      assert_nil game.hint

      assert_influence game, "Chile", ussr: 2
    end

  end
end
