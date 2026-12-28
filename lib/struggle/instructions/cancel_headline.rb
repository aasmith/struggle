module Instructions

  # Discards a player's headline before it is played. Does nothing if it has
  # already been played.

  class CancelHeadline < Instruction

    fancy_accessor :player

    needs :headlines

    def initialize(player:)
      super

      self.player = player
    end

    def action
      card = headlines.remove(player)

      if card
        log "%4s headline %s is cancelled." % [player, card.name]

        Discard.new(card_ref: card.ref)
      else
        log "%4s has no headline to cancel." % player
      end
    end

  end
end
