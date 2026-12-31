require "helper"

module CardEventTests
  class RomanianAbdicationTest < Struggle::Test

    def test_replaces_us_influence_with_ussr_control
      assert_influence play_with_influence(us: 2, ussr: 0), "Romania", ussr: 3
    end

    def test_only_adds_enough_for_control
      assert_influence play_with_influence(us: 2, ussr: 1), "Romania", ussr: 3
      assert_influence play_with_influence(us: 2, ussr: 2), "Romania", ussr: 3
    end

    def test_adds_nothing_when_ussr_has_enough_for_control
      assert_influence play_with_influence(us: 2, ussr: 4), "Romania", ussr: 4
    end

    def play_with_influence(us:, ussr:)
      game = game_with_event("RomanianAbdication")

      romania = game.countries.find("Romania")
      romania.add_influence(US,   us)
      romania.add_influence(USSR, ussr)

      assert_nil game.hint

      game
    end

  end
end
