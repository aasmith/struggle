module Instructions

  # Places an event in effect until the end of the turn. See ClearEventsThisTurn.
  #
  # The +player+ is the one who is affected by the event.

  class PlaceInEffectThisTurn < Instruction

    fancy_accessor :card_ref, :player

    needs :events_this_turn

    def initialize(card_ref:, player:)
      super

      self.card_ref = card_ref
      self.player = player
    end

    def action
      events_this_turn.add card_ref, player
    end

  end
end
