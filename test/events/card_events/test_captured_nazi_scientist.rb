require "helper"

module CardEventTests
  class CapturedNaziScientistTest < Struggle::Test

    def setup
      # The USSR is the phasing player.
      @game = game_with_event("CapturedNaziScientist")
    end

    def test_advances_one_space
      assert_nil @game.hint

      assert_equal 1, @game.space_race.position(USSR)

      # For being the first to launch a satellite
      assert_equal(-2, @game.victory_track.score)
    end

    def test_nothing_happens_at_the_end_of_the_space_race
      8.times { @game.space_race.advance(USSR) }

      assert_nil @game.hint

      assert_equal 8, @game.space_race.position(USSR)
      assert_equal 0, @game.victory_track.score
    end

  end
end
