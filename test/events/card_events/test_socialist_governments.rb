require "helper"

module CardEventTests
  class SocialistGovernmentsTest < Struggle::Test

    def setup
      @game = game_with_event("SocialistGovernments")

      %w(France Italy Poland).each do |name|
        @game.countries.find(name).add_influence(US, 3)
      end
    end

    def test_ussr_removes_three_with_up_to_two_per_country
      assert_move_rejected @game, USSR, remove_influence(US, "France", 3)

      assert_move_accepted @game, USSR, remove_influence(US, "France", 2)
      assert_move_rejected @game, USSR, remove_influence(US, "France")

      assert_move_accepted @game, USSR, remove_influence(US, "Italy")

      assert_nil @game.hint
    end

    def test_only_in_western_europe
      assert_move_rejected @game, USSR, remove_influence(US, "Poland")
    end

    def test_nothing_happens_after_the_iron_lady
      @game.events_in_effect.add "TheIronLady"

      assert_nil @game.hint

      assert_influence @game, "France", us: 3
    end

  end
end
