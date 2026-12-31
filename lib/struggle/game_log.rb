# Everything that has happened in a game, in words, from the first line to the latest.
#
# Both players can read it, so it can't have anything in it that only one of them should
# know. See Move#rejected_because for explaining something to one player.

class GameLog

  def initialize
    @lines = []
  end

  def write(*lines)
    @lines.concat(lines)
  end

  # A copy of the lines so far, which can't be changed.

  def lines
    @lines.dup.freeze
  end

  def inspect
    "<Game log with %s lines>" % @lines.size
  end

end
