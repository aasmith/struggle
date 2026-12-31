require "helper"

module CardEventTests
  class ShuttleDiplomacyTest < Struggle::Test

    MIDDLE_EAST = ["Egypt", "Iran", "Iraq", "Israel", "Libya", "Saudi Arabia"]

    def setup
      @game = Game.new
      put_in_effect @game, "ShuttleDiplomacy", by: US
    end

    def test_ussr_loses_control_of_the_region
      control USSR, "Jordan", *MIDDLE_EAST

      # 5 for domination, and 1 for each of the other 5 battlegrounds. Without
      # the event it would be 7 for control, and 6 battlegrounds.
      assert_equal(-10, score("MiddleEastScoring"))
    end

    def test_ussr_loses_presence_with_a_single_country
      control USSR, "Iraq"

      assert_equal 0, score("MiddleEastScoring")
    end

    def test_us_does_not_gain_control_of_the_region
      control USSR, "Iraq"
      control US, "Jordan", *(MIDDLE_EAST - ["Iraq"])

      # 5 for domination, and 1 for each battleground
      assert_equal 10, score("MiddleEastScoring")
    end

    # Japan is next to the US, so is worth another point to the USSR. The others come
    # before and after it on the list of countries, which shouldn't matter.
    def test_japan_is_chosen_over_other_battlegrounds
      %w(Pakistan India).each do |name|
        setup
        control USSR, name, "Japan", "Vietnam"

        # 7 for domination, and 1 for the other battleground
        assert_equal(-8, score("AsiaScoring"), name)
      end
    end

    def test_only_applies_once
      control USSR, "Iraq"

      score "MiddleEastScoring"

      assert_shuttle_used

      # 3 for presence, and 1 for the battleground
      assert_equal(-4, score("MiddleEastScoring"))
    end

    def test_used_even_if_the_ussr_has_no_battlegrounds
      score "AsiaScoring"

      assert_shuttle_used
    end

    def test_not_used_by_other_regions
      control USSR, "Thailand", "Cuba"

      # 2 for Thailand
      assert_equal(-2, score("SoutheastAsiaScoring"))

      # 1 for presence, 1 for the battleground, and 1 for being next to the US
      assert_equal(-5, score("CentralAmericaScoring"))

      refute_shuttle_used
    end

    def test_does_not_apply_to_final_scoring
      control USSR, "Iraq", "India"

      @game.engine.add_work_item Instructions::FinalScoring.new
      assert_nil @game.hint

      # 4 for each of the Middle East and Asia, and 1 for The China Card
      assert_equal(-9, @game.victory_track.score)

      refute_shuttle_used
    end

    def control(player, *country_names)
      country_names.each { |name| take_control(@game, player, name) }
    end

    def score(card_ref)
      @game.engine.add_work_item @game.events.find(card_ref)
      assert_nil @game.hint

      @game.victory_track.score
    end

    def assert_shuttle_used
      refute_includes @game.events_in_effect, "ShuttleDiplomacy"

      assert_empty @game.limbo
      assert_includes @game.discards.map(&:ref), "ShuttleDiplomacy"
    end

    def refute_shuttle_used
      assert_includes @game.events_in_effect, "ShuttleDiplomacy"

      assert_equal %w(ShuttleDiplomacy), @game.limbo.map(&:ref)
      refute_includes @game.discards.map(&:ref), "ShuttleDiplomacy"
    end

  end
end
