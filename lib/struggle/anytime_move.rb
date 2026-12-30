# Include this in an instruction that a player can choose at any time, as long as
# the game is waiting for them. They still have to make the move that it is waiting
# for afterwards.
#
# The player can't interrupt their opponent.

module AnytimeMove

  # Is the player able to do this right now?

  def allowed?
    raise NotImplementedError
  end

end
