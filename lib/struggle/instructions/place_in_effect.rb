module Instructions

  # Places an event in effect until it is cancelled. See CancelEffect.
  #
  # The +effect+ is what it does, in words for the players, such as "NATO can now be played
  # for the event." The +modifier+ describes the same thing to the game, if it needs one.
  #
  # Use +announce+ if the log shouldn't say so, as it already has.

  class PlaceInEffect < Instruction

    fancy_accessor :card_ref, :effect, :modifier, :announce

    needs :events_in_effect, :cards

    def initialize(card_ref:, effect:, modifier: nil, announce: true)
      super

      self.card_ref = card_ref
      self.effect = effect
      self.modifier = modifier
      self.announce = announce
    end

    def action
      log "%s: %s" % [cards.find_by_ref(card_ref).name, effect] if announce

      events_in_effect.add card_ref, modifier, effect: effect
    end

  end
end
