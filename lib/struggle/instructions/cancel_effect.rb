module Instructions

  # Ends the effects of an event, no matter how long they were going to last.

  class CancelEffect < Instruction

    fancy_accessor :card_ref

    needs :events_in_effect, :events_this_turn

    def initialize(card_ref:)
      super

      self.card_ref = card_ref
    end

    def action
      events_in_effect.remove card_ref
      events_this_turn.remove card_ref
    end

  end
end
