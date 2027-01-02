module Instructions

  # Shows a player's hand to their opponent, as it is right now. They don't get to
  # see any cards that are added later, see Ruling #10. For an event that lasts
  # longer, also use a RevealedHand.
  #
  # The China Card is never part of a hand, and everyone knows who has it.

  class RevealHand < Instruction

    fancy_accessor :player

    needs :hands

    def initialize(player:)
      super

      self.player = player
    end

    def action
      hand = hands.get(player)

      if hand.empty?
        log "%4s has no cards to reveal." % player
      else
        reveal "%4s reveals their hand: %s" % [player, hand.map(&:name).join(", ")]
      end
    end

  end
end
