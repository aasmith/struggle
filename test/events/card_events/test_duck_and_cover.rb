require "helper"

module CardEventTests
  class DuckAndCoverTest < Struggle::Test

    def test_awards_five_minus_the_new_defcon
      { 5 => 1, 4 => 2, 3 => 3 }.each do |defcon, vp|
        game = play_at_defcon(defcon)

        assert_equal defcon - 1, game.defcon.value
        assert_equal vp, game.victory_track.score
      end
    end

    def test_phasing_player_loses_at_defcon_two
      game = play_at_defcon(2)

      assert_equal US, game.victory.winner, "The USSR was the phasing player"
      assert_equal 0, game.victory_track.score, "The game was already over"
    end

    def play_at_defcon(value)
      game = Game.new
      game.defcon.set(value)

      game.engine.add_work_item Events::CardEvents::DuckAndCover.new
      game.hint

      game
    end

  end
end
