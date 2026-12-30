require "helper"

module CardEventTests
  class BrushWarTest < Struggle::Test

    Invasion = Events::CardEvents::BrushWar::Invasion

    def test_lost_on_two
      result = invade(Invasion, "Nicaragua", roll: 2)

      assert_war_loss "Nicaragua", result, military_ops: 3
    end

    def test_won_on_three
      result = invade(Invasion, "Nicaragua", roll: 3)

      assert_war_victory "Nicaragua", result, vp: 1, military_ops: 3
    end

    def test_only_in_countries_with_a_stability_of_one_or_two
      game = game_with_event("BrushWar")

      assert_move_rejected game, USSR, brush_war("Cuba")
      assert_move_accepted game, USSR, brush_war("Italy")
    end

    def test_not_in_countries_protected_by_nato
      game = game_with_event("BrushWar")
      game.events_in_effect.add "Nato"

      take_control(game, US, "Italy")

      assert_move_rejected game, USSR, brush_war("Italy")

      # Not controlled by the US
      assert_move_accepted game, USSR, brush_war("Greece")
    end

    def brush_war(country_name)
      Invasion.new(country_name: country_name)
    end

  end
end
