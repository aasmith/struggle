require "helper"

module CardEventTests
  class UssuriRiverSkirmishTest < Struggle::Test

    def setup
      @game = game_with_event("UssuriRiverSkirmish")
    end

    def test_us_claims_china_card_from_ussr
      @game.china_card.holder   = USSR
      @game.china_card.playable = false

      assert_nil @game.hint

      assert @game.china_card.playable_by?(US), "Should be claimed face up"
    end

    def test_us_places_four_in_asia_if_they_have_the_china_card
      @game.china_card.holder = US

      assert_move_rejected @game, US, add_influence(US, "Japan", 3)

      assert_move_accepted @game, US, add_influence(US, "Japan", 2)
      assert_move_rejected @game, US, add_influence(US, "Japan")

      # Southeast Asia is part of Asia
      assert_move_accepted @game, US, add_influence(US, "Vietnam", 2)

      assert_nil @game.hint
    end

    def test_only_in_asia
      @game.china_card.holder = US

      assert_move_rejected @game, US, add_influence(US, "Iran")
    end

  end
end
