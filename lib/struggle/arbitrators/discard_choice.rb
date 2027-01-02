module Arbitrators

  # Allows a player to discard cards from their hand, one at a time, up to the
  # +limit+. They can stop at any time by playing a Noop instruction.
  #
  # The China Card is never in a hand, so it can't be discarded.

  class DiscardChoice < MoveArbitrator

    fancy_accessor :player, :limit

    needs :cards, :hands

    def initialize(player:, limit: 1)
      super

      self.player = player
      self.limit = limit

      @discarded = 0
    end

    def after_execute(move)
      return complete if noop?(move)

      @discarded += 1

      complete if @discarded == limit
    end

    # There is no decision to make if there is nothing to discard.

    def complete?
      super || hands.hand(player).empty?
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || discarding_own_card?(move))
    end

    def question
      @discarded.zero? ? "Discard a card" : "Discard another card"
    end

    def describe_passing
      @discarded.zero? ? "Don't discard a card" : "Stop discarding"
    end

    def possible_instructions
      discards = hands.hand(player).map do |card|
        Instructions::DiscardFromHand.new(player: player, card_ref: card.ref)
      end

      [*discards, Instructions::Noop.new]
    end

    def reason_to_leave_out(card)
      "can't be discarded"
    end

    def discarding_own_card?(move)
      return false unless Instructions::DiscardFromHand === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card)
    end

  end
end
