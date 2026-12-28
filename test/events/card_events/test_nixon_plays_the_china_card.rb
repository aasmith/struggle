require "helper"

module CardEventTests
  class NixonPlaysTheChinaCardTest < Struggle::Test

    def setup
      @game = game_with_event("NixonPlaysTheChinaCard")
    end

    def test_us_claims_china_card_from_ussr
      @game.china_card.holder = USSR

      assert_nil @game.hint

      assert_equal US, @game.china_card.holder
      refute @game.china_card.playable?, "Should be claimed face down"

      assert_equal 0, @game.victory_track.score
    end

    def test_us_is_awarded_two_vp_if_they_have_the_china_card
      @game.china_card.holder = US

      assert_nil @game.hint

      assert_equal 2, @game.victory_track.score
    end

  end
end
