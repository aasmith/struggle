module Instructions

  # Ends the effects of an event, no matter how long they were going to last. Does nothing
  # if it isn't in effect.

  class CancelEffect < Instruction

    fancy_accessor :card_ref

    needs :events_in_effect, :events_this_turn, :cards

    def initialize(card_ref:)
      super

      self.card_ref = card_ref
    end

    def action
      return unless in_effect?

      log "%s is no longer in effect." % cards.find_by_ref(card_ref).name

      events_in_effect.remove card_ref
      events_this_turn.remove card_ref
    end

    def in_effect?
      events_in_effect.include?(card_ref) ||
        [US, USSR].any? { |player| events_this_turn.affecting(player).include?(card_ref) }
    end

  end
end
