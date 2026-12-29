require "helper"

module CardEventTests
  class NuclearSubsTest < Struggle::Test

    def setup
      @game = Game.new(die: OneSidedDie.new(1))
      put_in_effect @game, "NuclearSubs", by: US
    end

    def test_us_coup_in_a_battleground_does_not_affect_defcon
      influence_removed_by_coup @game, US, "Iran"

      assert_equal 5, @game.defcon.value
      assert_equal 4, @game.military_ops.value(US)
    end

    def test_ussr_coup_in_a_battleground_still_affects_defcon
      influence_removed_by_coup @game, USSR, "Iran"

      assert_equal 4, @game.defcon.value
    end

    def test_ends_with_the_turn
      @game.engine.add_work_item Instructions::ClearEventsThisTurn.new
      assert_nil @game.hint

      influence_removed_by_coup @game, US, "Iran"

      assert_equal 4, @game.defcon.value
    end

  end
end
