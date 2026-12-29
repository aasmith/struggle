module Instructions

  # Places an event in effect until it is cancelled. See CancelEffect.
  #
  # The +modifier+ describes what it changes, if anything.

  class PlaceInEffect < Instruction

    fancy_accessor :card_ref, :modifier

    needs :events_in_effect

    def initialize(card_ref:, modifier: nil)
      super

      self.card_ref = card_ref
      self.modifier = modifier
    end

    def action
      events_in_effect.add card_ref, modifier
    end

  end
end
