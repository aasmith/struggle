# Include this in a modifier for events that limit which cards a player can use.
#
# Only affects the card that a player chooses for their own action round, or as
# their headline. It doesn't affect cards that they play because of an event.

module CardRestriction

  # Can the player use their action round for this? The +play+ is a PlayCard, or a
  # DiscardFromHand if they are in a Trap.

  def allows_play?(play, player)
    true
  end

  def allows_headline?(card, player)
    true
  end

  # Says in a few words why a card can't be played, for the player who wants to use it. See
  # MoveArbitrator#reason_to_leave_out.
  def reason
    raise NotImplementedError
  end

end
