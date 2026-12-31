require "helper"

module CardEventTests
  class BrushWarTest < Struggle::Test

    Invasion = Events::CardEvents::BrushWar::Invasion

    def test_lost_on_two
      result = invade(Invasion, "Nicaragua", roll: 2)

      assert_war_loss "Nicaragua", result, military_ops: 3
    end

    def test_won_on_three_to_six
      [3, 6].each do |roll|
        result = invade(Invasion, "Nicaragua", roll: roll)

        assert_war_victory "Nicaragua", result, vp: 1, military_ops: 3
      end
    end

    # The USSR is invading. Mexico is next to the US, which counts in the same way as
    # a neighbor that the US controls. See Ruling #12.
    def test_roll_is_reduced_next_to_the_opponents_superpower
      result = invade(Invasion, "Mexico", roll: 3)

      assert_war_loss "Mexico", result, military_ops: 3

      result = invade(Invasion, "Mexico", roll: 4)

      assert_war_victory "Mexico", result, vp: 1, military_ops: 3
    end

    def test_no_difference_next_to_own_superpower
      result = invade(Invasion, "Afghanistan", roll: 3)

      assert_war_victory "Afghanistan", result, vp: 1, military_ops: 3
    end

    # Cuba has a stability of 3.
    def test_only_in_countries_with_a_stability_of_one_or_two
      %w(Nicaragua Italy).each do |name|
        game = game_with_event("BrushWar")

        assert_move_rejected game, USSR, brush_war("Cuba")
        assert_move_accepted game, USSR, brush_war(name)
      end
    end

    def test_us_control_makes_no_difference_without_nato
      game = game_with_event("BrushWar")
      take_control(game, US, "Italy")

      assert_move_accepted game, USSR, brush_war("Italy")
    end

    def test_nato_only_protects_countries_in_europe
      game = game_with_event("BrushWar")
      game.events_in_effect.add "Nato"

      take_control(game, US, "Iran")

      assert_move_accepted game, USSR, brush_war("Iran")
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
