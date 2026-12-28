module Instructions

  # Places an event in effect until the end of the turn. See ClearEventsThisTurn.

  class PlaceInEffectThisTurn < Instruction

    fancy_accessor :card_ref

    needs :events_this_turn

    def initialize(card_ref:)
      super

      self.card_ref = card_ref
    end

    def action
      events_this_turn.add card_ref
    end

  end
end
