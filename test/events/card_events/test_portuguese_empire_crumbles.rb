require "helper"

module CardEventTests
  class PortugueseEmpireCrumblesTest < Struggle::Test

    def test_adds_ussr_influence
      game = game_with_event("PortugueseEmpireCrumbles")

      assert_nil game.hint

      assert_influence game, "Angola",            ussr: 2
      assert_influence game, "SE African States", ussr: 2
    end

  end
end
