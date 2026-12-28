require "helper"

module CardEventTests
  class CulturalRevolutionTest < Struggle::Test

    def setup
      @game = game_with_event("CulturalRevolution")
      @game.china_card.playable = false
    end

    def test_ussr_claims_china_card_from_us
      @game.china_card.holder = US

      assert_nil @game.hint

      assert @game.china_card.playable_by?(USSR), "Should be claimed face up"
      assert_equal 0, @game.victory_track.score
    end

    def test_ussr_is_awarded_one_vp_if_they_have_the_china_card
      @game.china_card.holder = USSR

      assert_nil @game.hint

      assert_equal(-1, @game.victory_track.score)
    end

  end
end
