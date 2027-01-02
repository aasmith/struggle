module Instructions

  # Places an event in effect until the end of the turn. See
  # ClearEventsThisTurn.
  #
  # The +player+ is the one who is affected by the event. The +modifier+
  # describes what it changes for them, if anything.
  #
  # See PlaceInEffect for the +effect+. An event that affects both players is placed once
  # for each of them, but it only has to +announce+ it once.

  class PlaceInEffectThisTurn < Instruction

    fancy_accessor :card_ref, :player, :effect, :modifier, :announce

    needs :events_this_turn, :cards

    def initialize(card_ref:, player:, effect:, modifier: nil, announce: true)
      super

      self.card_ref = card_ref
      self.player = player
      self.effect = effect
      self.modifier = modifier
      self.announce = announce
    end

    def action
      log "%s: %s" % [cards.find_by_ref(card_ref).name, effect] if announce

      events_this_turn.add card_ref, player, modifier, effect: effect
    end

  end
end
