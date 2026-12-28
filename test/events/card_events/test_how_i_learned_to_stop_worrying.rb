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

    def set_defcon(amount)
      assert_move_accepted @game, USSR,
        Instructions::SetDefcon.new(amount: amount)
    end

  end
end
