# Include this in a modifier for events that do something when another card is
# played. Both methods return any instructions to be executed.
#
# These are only called once for each card, even if it is used for both the event
# and operations. If an event only lasts for the turn, then they are only called
# when the player it affects is the one playing the card.
#
# See ActionRoundReaction for events that depend on a certain action round.

module CardPlayReaction

  # Called as a card is played, before it does anything. The +card_action+ is what
  # it is being played for, or whichever comes first if the event and operations
  # both happen. That is never SPACE, as spacing a card prevents its event.

  def before_card_played(card, player, card_action)
    []
  end

  # Called once a card has been played, at the end of an action round or
  # headline.

  def after_card_played(card, player)
    []
  end

end
