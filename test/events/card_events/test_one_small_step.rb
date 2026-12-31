require "helper"

module CardEventTests
  class OneSmallStepTest < Struggle::Test

    def test_advances_two_spaces_when_behind
      game = play(us: 3, ussr: 0)

      assert_equal 2, game.space_race.position(USSR)

      assert_equal 0, game.victory_track.score,
        "Points are not awarded for the space in between"
    end

    def test_nothing_happens_when_not_behind
      assert_equal 1, play(us: 1, ussr: 1).space_race.position(USSR)
      assert_equal 2, play(us: 1, ussr: 2).space_race.position(USSR)
    end

    def test_advances_one_space_when_that_is_all_there_is
      assert_equal 8, play(us: 8, ussr: 7).space_race.position(USSR)
    end

    # The USSR is the phasing player.
    def play(us:, ussr:)
      game = game_with_event("OneSmallStep")

      us.times   { game.space_race.advance(US)   }
      ussr.times { game.space_race.advance(USSR) }

      assert_nil game.hint
      assert_equal %w(OneSmallStep), game.discards.map(&:ref)

      game
    end

  end
end
