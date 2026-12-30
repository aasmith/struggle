module Instructions

  # The player has discarded a card, so now rolls to escape from a Trap.

  class AttemptEscape < Instruction

    fancy_accessor :player, :card_ref

    needs :die

    ESCAPE = 1..4

    # The +card_ref+ is the event that they are trapped by.

    def initialize(player:, card_ref:)
      super

      self.player = player
      self.card_ref = card_ref
    end

    def action
      roll = die.roll

      log "%4s rolls %s, and needs %s or less to escape." % [
        player, roll, ESCAPE.end
      ]

      if ESCAPE.include?(roll)
        log "%4s escapes!" % player

        CancelEffect.new(card_ref: card_ref)
      else
        log "%4s is still trapped." % player

        []
      end
    end

  end
end
