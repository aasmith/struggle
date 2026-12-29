require "helper"

# The China Card doesn't have an event, but is worth more when all of its points
# are spent in Asia.

module CardEventTests
  class TheChinaCardTest < Struggle::Test

    def setup
      @game = Game.new
    end

    def test_worth_one_more_in_asia
      [US, USSR].each do |player|
        assert_equal 5, ops_value_in("India",   @game, player, "TheChinaCard")
        assert_equal 5, ops_value_in("Vietnam", @game, player, "TheChinaCard")
        assert_equal 4, ops_value_in("Egypt",   @game, player, "TheChinaCard")
      end
    end

    def test_other_cards_are_not_affected
      assert_equal 4, ops_value_in("India", @game, USSR, "MarshallPlan")
    end

    def test_accumulates_with_vietnam_revolts
      @game.events_this_turn.add "VietnamRevolts", USSR

      assert_equal 6, ops_value_in("Vietnam", @game, USSR, "TheChinaCard")
      assert_equal 5, ops_value_in("India",   @game, USSR, "TheChinaCard")
    end

    # The example from rule 7.4.
    def test_played_in_southeast_asia_with_vietnam_revolts_and_red_scare
      @game.engine.add_work_item(
        Instructions::HeadlinePhase.new,
        Instructions::PlayerActionRound.new(player: USSR)
      )

      choose_headline @game, USSR, "VietnamRevolts"
      choose_headline @game, US,   "RedScarePurge"

      assert_move_accepted @game, USSR, Instructions::PlayCard.new(
        player: USSR, card_ref: "TheChinaCard", card_action: INFLUENCE
      )

      5.times do
        assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam")
      end

      assert_nil @game.hint, "Should be worth 5 ops"

      # Vietnam Revolts adds the other 2
      assert_influence @game, "Vietnam", ussr: 7
      assert_equal US, @game.china_card.holder
    end

  end
end
