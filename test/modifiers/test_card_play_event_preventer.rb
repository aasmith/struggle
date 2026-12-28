require "helper"

module ModifierTests
  class CardPlayEventPreventerTest < Struggle::Test

    def setup
      @move = Move.new(
        player: US,
        instruction: Instructions::PlayCard.new(
          player: US,
          card_ref: "Nato",
          card_action: :event
        )
      )

      @mod = Modifiers::Permission::CardPlayEventPreventer.new(
        card_ref: "Nato",
          reason: "A reason why the card can't be played"
      )
      @mod.cards = TEST_CARDS
    end

    def test_can_play_unblocked_card
      @move.instruction.card_ref = "Blockade"
      assert @mod.allows?(@move)
    end

    def test_cannot_play_blocked_card
      refute @mod.allows?(@move)
    end

    # The opponent has to resolve the event as part of playing the card for
    # operations. The event itself knows that it should do nothing.
    def test_opponent_can_trigger_blocked_event
      @move.player = USSR
      @move.instruction.player = USSR

      assert @mod.allows?(@move)
    end
  end
end
