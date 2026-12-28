module Arbitrators

  # Allows a player to discard one card from their hand. They can pass by playing
  # a Noop instruction.
  #
  # The China Card is never in a hand, so it can't be discarded.

  class DiscardChoice < MoveArbitrator

    fancy_accessor :player

    needs :cards, :hands

    def initialize(player:)
      super

      self.player = player
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || discarding_own_card?(move))
    end

    def noop?(move)
      Instructions::Noop === move.instruction
    end

    def discarding_own_card?(move)
      return false unless Instructions::DiscardFromHand === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card)
    end

  end
end
