# Include this to find out if a card can be played for the event right now. This is
# only about what the card itself asks for. An event can also be prevented by
# another one, see Modifiers::Permission::CardPlayEventPreventer.
#
# Also provides +hands+ and +headline_phase+, so there is no need to ask for them.

module EventRequirements

  def self.included(base)
    base.needs :hands, :headline_phase
  end

  def event_requirements_met?(card, player)
    return false if headline_phase && card.prevent_in_headline?

    !card.needs_opponent_card? || opponent_card_in_hand?(player)
  end

  def opponent_card_in_hand?(player)
    hands.hand(player).any? { |card| card.side == player.opponent }
  end

end
