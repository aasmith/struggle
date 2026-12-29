module Instructions

  # Places an event in effect until the end of the turn. See
  # ClearEventsThisTurn.
  #
  # The +player+ is the one who is affected by the event. The +modifier+
  # describes what it changes for them, if anything.

  class PlaceInEffectThisTurn < Instruction

    fancy_accessor :card_ref, :player, :modifier

    needs :events_this_turn

    def initialize(card_ref:, player:, modifier: nil)
      super

      self.card_ref = card_ref
      self.player = player
      self.modifier = modifier
    end

    def action
      events_this_turn.add card_ref, player, modifier
    end

  end
end
