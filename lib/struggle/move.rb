# What a player has decided to do, as an instruction for the game to carry out.
#
# The move and its instruction can both have a player, as they mean different things:
#
#  * The player of the move is the one who made the decision.
#  * The player of the instruction is the one it happens to.
#
# These are nearly always the same. The exception is Aldrich Ames Remix, where the
# USSR chooses a card for the US to discard.
#
# An instruction needs a player of its own because the game also carries them out
# without a move. For example, Five Year Plan can play a card for the US.

class Move
  attr_accessor :player, :instruction

  def initialize(player: nil, instruction: nil)
    self.player = player
    self.instruction = instruction

    @executed = false
  end

  # Sets the player of the instruction to the player making the move, unless it already
  # has one. Does nothing if this kind of instruction doesn't have a player.
  #
  # This saves players from having to say who they are twice. Some instructions rely on
  # it, such as OlympicGames::Boycott, as they are never created with a player.
  #
  # An instruction that happens to the other player still has to say so. For example,
  # with Aldrich Ames Remix the USSR has to say that it's the US who is discarding.
  # Otherwise this makes it a discard by the USSR, and the move is rejected.

  def fill_in_player
    return unless instruction.respond_to?(:player=)

    instruction.player ||= player
  end

  def execute
    results = instruction.execute
    @executed = true
    results
  end

  def executed?
    @executed
  end

  def to_s
    "Move: %s, %s" % [player, instruction.inspect]
  end
end
