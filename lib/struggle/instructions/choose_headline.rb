module Instructions

  # Sets aside a card from the player's hand, to be played as their headline.

  class ChooseHeadline < Instruction

    fancy_accessor :player, :card_ref

    needs :cards, :hands, :headlines

    def initialize(player:, card_ref:)
      super

      self.player = player
      self.card_ref = card_ref
    end

    def action
      card = cards.find_by_ref(card_ref)

      hands.remove(player, card)
      headlines.add(player, card)

      log "%4s has chosen a headline" % player
    end

    # Leaves out the card, as the choice is a secret. Moves are written to the
    # log when they are rejected.
    def inspect
      "I::ChooseHeadline(player: %s)" % player
    end

  end
end
