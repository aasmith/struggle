require "helper"

module CardEventTests
  class ArmsRaceTest < Struggle::Test

    # DEFCON is at 3, so that many military ops are required.

    def test_three_vp_for_having_more_than_opponent_and_enough_for_defcon
      assert_equal(-3, score(USSR, us: 1, ussr: 3))
      assert_equal 3,  score(US,   us: 3, ussr: 1)
      assert_equal 3,  score(US,   us: 5, ussr: 1)
    end

    def test_one_vp_for_only_having_more_than_opponent
      assert_equal(-1, score(USSR, us: 1, ussr: 2))
    end

    def test_nothing_for_having_the_same_or_less
      assert_equal 0, score(USSR, us: 3, ussr: 3)
      assert_equal 0, score(USSR, us: 4, ussr: 3)
    end

    def score(phasing_player, us:, ussr:)
      game = game_with_event("ArmsRace")
      game.phasing_player.player = phasing_player
      game.defcon.set(3)

      game.military_ops.increment(US,   us)
      game.military_ops.increment(USSR, ussr)

      assert_nil game.hint
      assert_equal %w(ArmsRace), game.discards.map(&:ref)

      game.victory_track.score
    end

  end
end
