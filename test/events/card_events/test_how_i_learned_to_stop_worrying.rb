require "helper"

module CardEventTests
  class HowILearnedToStopWorryingTest < Struggle::Test

    def setup
      @game = Game.new

      @game.engine.add_work_item(
        Events::CardEvents::HowILearnedToStopWorrying.new,
        Arbitrators::CardPlay.new(player: US)
      )
    end

    def test_sets_defcon_and_awards_military_ops
      set_defcon 3

      assert_equal 3, @game.defcon.value
      assert_equal 5, @game.military_ops.value(USSR)

      assert @game.hint, "The US should get to play next"
    end

    def test_setting_defcon_to_one_loses_the_game
      set_defcon 1

      assert_nil @game.hint, "The US should not get to play"

      assert_equal US, @game.victory.winner
    end

    def test_defcon_can_be_left_as_it_is
      @game.defcon.set(4)

      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_equal 4, @game.defcon.value
      assert_equal 5, @game.military_ops.value(USSR)
    end

    def test_opponent_cannot_choose
      assert_move_rejected @game, US, Instructions::SetDefcon.new(amount: 3)
      assert_move_rejected @game, US, Instructions::Noop.new
    end

    # Adding influence also has an amount, but isn't one of the choices.
    def test_nothing_else_can_be_done_instead
      assert_move_rejected @game, USSR, add_influence(USSR, "Cuba", 3)
    end

    def set_defcon(amount)
      assert_move_accepted @game, USSR,
        Instructions::SetDefcon.new(amount: amount)
    end

  end
end
