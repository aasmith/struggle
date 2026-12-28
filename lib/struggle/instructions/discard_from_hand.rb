module Instructions

  # Discards a card from the player's hand, without playing it.

  class DiscardFromHand < Instruction

    fancy_accessor :player, :card_ref

    def initialize(player:, card_ref:)
      super

      self.player = player
      self.card_ref = card_ref
    end

    def action
      log "%4s discards a card from their hand" % player

      [
        RemoveCardFromHand.new(player: player, card_ref: card_ref),
        Discard.new(card_ref: card_ref)
      ]
    end

  end
end
