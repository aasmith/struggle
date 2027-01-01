# Include this in a modifier for events that let a player do something at any time, for as
# long as the event affects them.
#
# These are in addition to whatever the game is waiting for. Each of the instructions has
# to include AnytimeMove.

module AnytimeOffer

  # Lists what the player could do, as instructions. Like an arbitrator, it doesn't
  # matter if some of them aren't allowed right now.

  def possible_instructions(player)
    raise NotImplementedError
  end

end
