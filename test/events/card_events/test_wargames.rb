require "helper"

module CardEventTests
  class WargamesTest < Struggle::Test

    def test_nothing_happens_when_defcon_above_two
      event = Events::CardEvents::Wargames.new
      event.defcon = FakeDefcon.new(3)

      instructions = event.execute

      assert_equal [Instructions::Discard], instructions.map(&:class)
    end

    def test_wargames_occur_at_defcon_two
      event = Events::CardEvents::Wargames.new
      event.phasing_player = US
      event.defcon = FakeDefcon.new(2)

      instructions = event.execute

      assert_equal [Arbitrators::Basic, Instructions::Remove],
        instructions.map(&:class)

      arb, _ = instructions

      assert_equal US, arb.player
      assert_equal Events::CardEvents::Wargames::INPUTS, arb.allows
    end

    # The USSR plays the card, so the US is given 6 VP. Whoever is then ahead
    # wins the game.

    def test_player_wins_if_still_ahead
      game = end_game_when_ahead(USSR, 7)

      assert_equal(-1, game.victory_track.score)
      assert_equal USSR, game.victory.winner
    end

    def test_opponent_wins_if_put_ahead
      game = end_game_when_ahead(USSR, 5)

      assert_equal 1, game.victory_track.score
      assert_equal US, game.victory.winner
    end

    def test_draw_if_nobody_is_ahead
      game = end_game_when_ahead(USSR, 6)

      assert_equal 0, game.victory_track.score
      assert_nil game.victory.winner
    end

    def test_opponent_wins_if_given_enough_for_twenty_vp
      game = end_game_when_ahead(US, 14)

      assert_equal US, game.victory.winner
      assert_equal "20 Victory Points", game.victory.reason
    end

    def test_can_decline
      game = game_at_defcon_two

      assert_move_accepted game, USSR, Instructions::Noop.new

      assert game.hint, "The US should get to play next"
      assert_equal 0, game.victory_track.score

      # The event was still played, as DEFCON allowed it.
      assert_includes game.removed, game.cards.find_by_ref("Wargames")
    end

    def end_game_when_ahead(player, vp)
      game = game_at_defcon_two
      game.victory_track.award(player, vp)

      assert_move_accepted game, USSR,
        Instructions::WargamesAwardVpAndEndGame.new

      assert_nil game.hint, "The US should not get to play"

      game
    end

    def game_at_defcon_two
      game = Game.new
      game.defcon.set(2)

      game.engine.add_work_item(
        Events::CardEvents::Wargames.new,
        Arbitrators::CardPlay.new(player: US)
      )

      game
    end

    FakeDefcon = Struct.new(:value)

  end
end

