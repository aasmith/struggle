module Instructions

  # Discards a card that has been kept on the board while it was in effect.

  class DiscardFromLimbo < Instruction

    fancy_accessor :card_ref

    needs :cards, :limbo, :discards

    def initialize(card_ref:)
      super

      self.card_ref = card_ref
    end

    def action
      card = cards.find_by_ref(card_ref)

      limbo.delete(card)
      discards << card

      log "%s is no longer in effect, and is discarded." % card.name
    end

  end
end
