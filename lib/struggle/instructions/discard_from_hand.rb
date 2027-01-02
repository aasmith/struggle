module Instructions

  # Discards a card from the player's hand, without playing it.

  class DiscardFromHand < Instruction

    fancy_accessor :player, :card_ref

    needs :cards

    def initialize(player:, card_ref:)
      super

      self.player = player
      self.card_ref = card_ref
    end

    def describe
      "Discard %s" % cards.find_by_ref(card_ref).name
    end

    def action
      log "%4s discards a card from their hand" % player
      show cards.find_by_ref(card_ref)

      [
        RemoveCardFromHand.new(player: player, card_ref: card_ref),
        Discard.new(card_ref: card_ref)
      ]
    end

  end
end
