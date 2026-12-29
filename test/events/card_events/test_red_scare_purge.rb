require "helper"

module CardEventTests
  class RedScarePurgeTest < Struggle::Test

    def setup
      @game = Game.new
    end

    def test_opponent_cards_are_worth_one_less
      { US => USSR, USSR => US }.each do |player, opponent|
        @game = Game.new

        play_event player

        assert_equal 2, ops_value(@game, opponent, "DuckAndCover")
        assert_equal 3, ops_value(@game, player,   "DuckAndCover")
      end
    end

    def test_cards_are_worth_at_least_one
      play_event US

      assert_equal 1, ops_value(@game, USSR, "TrumanDoctrine")
    end

    # Such as when it is brought back by SALT Negotiations.
    def test_effect_accumulates
      play_event US
      play_event US

      assert_equal 2, ops_value(@game, USSR, "MarshallPlan")
    end

    def test_both_players_can_be_affected
      play_event US
      play_event USSR

      assert_equal 2, ops_value(@game, US,   "DuckAndCover")
      assert_equal 2, ops_value(@game, USSR, "DuckAndCover")
    end

    def play_event(player)
      @game.phasing_player.player = player
      @game.engine.add_work_item Events::CardEvents::RedScarePurge.new

      assert_nil @game.hint
    end

  end
end
