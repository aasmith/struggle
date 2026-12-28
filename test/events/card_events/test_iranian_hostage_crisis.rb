require "helper"

module CardEventTests
  class IranianHostageCrisisTest < Struggle::Test

    def setup
      @game = game_with_event("IranianHostageCrisis")
    end

    def test_removes_us_influence_and_adds_ussr_influence
      @game.countries.find("Iran").add_influence(US, 3)

      assert_nil @game.hint

      assert_influence @game, "Iran", us: 0, ussr: 2
    end

    # Terrorism has tests for how it is affected by this.
    def test_stays_in_effect
      assert_nil @game.hint

      assert_includes @game.events_in_effect, "IranianHostageCrisis"
    end

  end
end
