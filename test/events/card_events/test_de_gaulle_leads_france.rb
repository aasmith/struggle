require "helper"

module CardEventTests
  class DeGaulleLeadsFranceTest < Struggle::Test

    def setup
      @game = game_with_event("DeGaulleLeadsFrance")
    end

    def test_removes_two_us_influence_and_adds_one_for_the_ussr
      @game.countries.find("France").add_influence(US, 3)

      assert_nil @game.hint

      assert_influence @game, "France", us: 1, ussr: 1
    end

    def test_removes_no_more_than_the_us_has
      @game.countries.find("France").add_influence(US, 1)

      assert_nil @game.hint

      assert_influence @game, "France", us: 0, ussr: 1
    end

    # NATO has tests for how it is affected by this.
    def test_stays_in_effect
      assert_nil @game.hint

      assert_includes @game.events_in_effect, "DeGaulleLeadsFrance"
    end

  end
end
