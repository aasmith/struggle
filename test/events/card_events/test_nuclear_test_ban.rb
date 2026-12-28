require "helper"

module CardEventTests
  class NuclearTestBanTest < Struggle::Test

    def test_awards_defcon_minus_two_and_then_improves_defcon_by_two
      # DEFCON before, points for the US, and DEFCON after
      [[2, 0, 4], [3, 1, 5], [4, 2, 5], [5, 3, 5]].each do |before, vp, after|
        game = game_with_event("NuclearTestBan")
        game.phasing_player.player = US
        game.defcon.set(before)

        assert_nil game.hint

        assert_equal vp,    game.victory_track.score
        assert_equal after, game.defcon.value
      end
    end

  end
end
