# Include this in a modifier for events that depend on what a player does with
# their next action round. Headlines are not action rounds.
#
# See CardPlayReaction for events that depend on the card, no matter when it is
# played.

module ActionRoundReaction

  # Called when the +player+ has chosen what to do, but before any of it happens.
  # The +play+ is a PlayCard, or a Noop if they passed. Returns any instructions
  # to be executed first.

  def before_action_round(play, player)
    []
  end

end
