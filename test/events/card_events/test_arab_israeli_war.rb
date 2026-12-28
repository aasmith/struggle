require "helper"

module CardEventTests
  class ArabIsraeliWarTest < Struggle::Test

    def test_lost_on_three
      game = play(roll: 3)

      assert_influence game, "Israel", us: 2

      assert_equal 0, game.victory_track.score
      assert_equal 2, game.military_ops.value(USSR)
    end

    def test_won_on_four
      game = play(roll: 4)

      assert_influence game, "Israel", ussr: 2

      assert_equal(-2, game.victory_track.score)
      assert_equal 2, game.military_ops.value(USSR)
    end

    def test_us_controlled_neighbors_reduce_the_roll
      neighbors = %w(Egypt Jordan)

      refute won? play(roll: 5, us_controls: neighbors)
      assert won? play(roll: 6, us_controls: neighbors)
    end

    def test_us_control_of_israel_reduces_the_roll
      refute won? play(roll: 4, us_controls: ["Israel"])
      assert won? play(roll: 5, us_controls: ["Israel"])
    end

    # The US may still trigger the event, by playing the card for operations.
    def test_nothing_happens_after_camp_david_accords
      game = play(roll: 6, in_effect: "CampDavidAccords")

      assert_influence game, "Israel", us: 2

      assert_equal 0, game.victory_track.score
      assert_equal 0, game.military_ops.value(USSR)
    end

    # The US always has some influence in Israel to begin with.
    def play(roll:, us_controls: [], in_effect: nil)
      game = game_with_event("ArabIsraeliWar", die: OneSidedDie.new(roll))
      game.countries.find("Israel").add_influence(US, 2)
      game.events_in_effect.add(in_effect) if in_effect

      us_controls.each { |name| take_control(game, US, name) }

      assert_nil game.hint

      game
    end

    def won?(game)
      game.countries.find("Israel").presence?(USSR)
    end

  end
end
