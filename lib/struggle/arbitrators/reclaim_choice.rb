module Arbitrators

  # Allows a player to take one card from the discards, unless it is a scoring
  # card. They can pass by playing a Noop instruction.

  class ReclaimChoice < MoveArbitrator

    fancy_accessor :player

    needs :cards, :discards

    def initialize(player:)
      super

      self.player = player
    end

    # There is no decision to make if there is nothing to take.

    def complete?
      super || discards.none? { |card| reclaimable?(card) }
    end

    def accepts?(move)
      correct_player?(move) && (noop?(move) || reclaiming?(move))
    end

    def question
      "Take a card from the discards"
    end

    def describe_passing
      "Don't take a card"
    end

    def possible_instructions
      reclaims = discards.map do |card|
        Instructions::ReclaimCard.new(player: player, card_ref: card.ref)
      end

      [*reclaims, Instructions::Noop.new]
    end

    def reason_to_leave_out(card)
      "not in the discards"
    end

    def reclaiming?(move)
      return false unless Instructions::ReclaimCard === move.instruction

      reclaimable? cards.find_by_ref(move.instruction.card_ref)
    end

    def reclaimable?(card)
      discards.include?(card) && !card.scoring?
    end

  end
end
