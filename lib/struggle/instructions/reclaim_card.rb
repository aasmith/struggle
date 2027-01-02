module Instructions

  # Takes a card from the discards, and adds it to the player's hand. Their
  # opponent gets to see which card it is.

  class ReclaimCard < Instruction

    fancy_accessor :player, :card_ref

    needs :cards, :hands, :discards

    def initialize(player:, card_ref:)
      super

      self.player = player
      self.card_ref = card_ref
    end

    def describe
      "Take %s from the discards" % cards.find_by_ref(card_ref).name
    end

    def action
      card = cards.find_by_ref(card_ref)

      discards.delete(card)
      hands.add(player, card)

      log "%4s takes %s from the discards" % [player, card.name]
      show card
    end

  end
end
