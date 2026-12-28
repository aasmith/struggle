require "helper"

module CardEventTests
  class JohnPaulIiElectedPopeTest < Struggle::Test

    def setup
      @game = game_with_event("JohnPaulIiElectedPope")
    end

    def test_removes_two_ussr_influence_and_adds_one_for_the_us
      @game.countries.find("Poland").add_influence(USSR, 3)

      assert_nil @game.hint

      assert_influence @game, "Poland", us: 1, ussr: 1
    end

    def test_removes_no_more_than_the_ussr_has
      @game.countries.find("Poland").add_influence(USSR, 1)

      assert_nil @game.hint

      assert_influence @game, "Poland", us: 1, ussr: 0
    end

    def test_allows_solidarity
      @game.engine.add_work_item(
        Instructions::PreventPlayOfEvent.new(
          card_ref: "Solidarity", reason: "Test"
        )
      )

      assert_nil @game.hint

      assert_includes @game.events_in_effect, "JohnPaulIiElectedPope"
      assert_empty @game.engine.permission_modifiers
    end

  end
end
