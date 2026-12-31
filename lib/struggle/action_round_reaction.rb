# Include this in a modifier for events that depend on what a player does with
# their next action round. Headlines are not action rounds. Both methods return
# any instructions to be executed.
#
# See CardPlayReaction for events that depend on the card, no matter when it is
# played.

module ActionRoundReaction

  # Called when the +player+ has chosen what to do, but before any of it happens.
  # The +play+ is a PlayCard, or a Noop if they passed. If they are in a Trap, then it
  # can also be a DiscardFromHand.

  def before_action_round(play, player)
    []
  end

  # Called once the player's action round is over.

  def after_action_round(player)
    []
  end

end
