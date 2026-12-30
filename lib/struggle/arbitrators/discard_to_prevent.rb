module Arbitrators

  # Something is about to happen, unless the player discards a card that is worth
  # enough operations. They let it happen by playing a Noop instruction.
  #
  # Always waits for the player, even when they don't have a suitable card.
  # Otherwise their opponent would find out something about their hand.

  class DiscardToPrevent < MoveArbitrator

    fancy_accessor :player, :minimum_value, :prevents

    needs :cards, :hands, :ops_modifiers

    # Everything in +prevents+ is executed if the player doesn't discard a card.

    def initialize(player:, minimum_value:, prevents:)
      super

      self.player = player
      self.minimum_value = minimum_value
      self.prevents = [*prevents]
    end

    def accept(move)
      results = super

      noop?(move) ? results + prevents : results
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || discarding_suitable_card?(move))
    end

    def noop?(move)
      Instructions::Noop === move.instruction
    end

    def discarding_suitable_card?(move)
      return false unless Instructions::DiscardFromHand === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card) && worth_enough?(card)
    end

    # Modifiers count, see 7.4.2. Scoring cards are never worth any operations, but
    # an OpsCounter would make them worth at least one.

    def worth_enough?(card)
      return false if card.scoring?

      card.ops_counter(ops_modifiers.for(player)).base_value >= minimum_value
    end

  end
end
