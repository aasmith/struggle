module Arbitrators

  # Something is about to happen, unless the player discards a card that is worth
  # enough operations. They let it happen by playing a Noop instruction.
  #
  # Always waits for the player, even when they don't have a suitable card.
  # Otherwise their opponent would find out something about their hand.

  class DiscardToPrevent < MoveArbitrator

    fancy_accessor :player, :minimum_value, :prevents, :passing

    needs :cards, :hands, :ops_modifiers

    # Everything in +prevents+ is executed if the player doesn't discard a card. Describe
    # that in +passing+, so that they know what they are choosing.

    def initialize(player:, minimum_value:, prevents:, passing:)
      super

      self.player = player
      self.minimum_value = minimum_value
      self.prevents = [*prevents]
      self.passing = passing
    end

    def accept(move)
      results = super

      noop?(move) ? results + prevents : results
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || discarding_suitable_card?(move))
    end

    def question
      "Discard a card worth at least %s ops" % minimum_value
    end

    def possible_instructions
      discards = hands.hand(player).map do |card|
        Instructions::DiscardFromHand.new(player: player, card_ref: card.ref)
      end

      [*discards, Instructions::Noop.new]
    end

    def reason_to_leave_out(card)
      card.china_card? ? "can't be discarded" : "worth too little"
    end

    def discarding_suitable_card?(move)
      return false unless Instructions::DiscardFromHand === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card) &&
        ops_modifiers.value(card, player) >= minimum_value
    end

    alias describe_passing passing

  end
end
