# Include this to find out if a player can choose to play a card for the event right
# now.
#
# A player doesn't always have a choice, such as when it's their opponent's card and
# they want the operations. The event still comes up, but PlayCard makes sure that
# it does nothing if it is prevented.
#
# Also provides +hands+, +headline_phase+ and +prevented_events+, so there is no need
# to ask for them.

module EventRequirements

  def self.included(base)
    base.needs :hands, :headline_phase, :prevented_events
  end

  def event_requirements_met?(card, player)
    return false if headline_phase && card.prevent_in_headline?
    return false if prevented_events.include?(card)

    !card.needs_opponent_card? || opponent_card_in_hand?(player)
  end

  # Tells the players why the event of the +card+ can't happen, if it's prevented.

  def explain_if_prevented(card)
    log prevented_events.reason(card) if prevented_events.include?(card)
  end

  def opponent_card_in_hand?(player)
    hands.hand(player).any? { |card| card.side == player.opponent }
  end

end
