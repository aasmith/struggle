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

    def test_player_can_end_the_game
      game = Game.new
      game.defcon.set(2)

      game.engine.add_work_item(
        Events::CardEvents::Wargames.new,
        Arbitrators::CardPlay.new(player: US)
      )

      assert_move_accepted game, USSR,
        Instructions::WargamesAwardVpAndEndGame.new

      assert_nil game.hint, "The US should not get to play"

      assert_equal USSR, game.victory.winner
      assert_equal 6, game.victory_track.score, "The US should be given 6 VP"
    end

    def test_opponent_wins_if_given_enough_vp
      game = Game.new
      game.defcon.set(2)
      game.victory_track.award(US, 14)

      game.engine.add_work_item Events::CardEvents::Wargames.new

      assert_move_accepted game, USSR,
        Instructions::WargamesAwardVpAndEndGame.new

      assert_equal US, game.victory.winner, "The US has 20 VP"
    end

    FakeDefcon = Struct.new(:value)

  end
end

