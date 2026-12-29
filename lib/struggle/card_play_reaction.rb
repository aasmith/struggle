# Include this in a modifier for events that do something when another card is
# played.

module CardPlayReaction

  # Called once a card has been played, at the end of an action round or
  # headline. Only happens once, even if the card was used for both the event
  # and operations. Returns any instructions to be executed.

  def after_card_played(card, player)
    []
  end

end
