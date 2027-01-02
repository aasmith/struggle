# Everything that has happened in a game, in words, from the first line to the latest.
#
# Both players can read it, so it can't have anything in it that only one of them should
# know. See Move#rejected_because for explaining something to one player.

class GameLog

  # How many times something has become known that was a secret until then, such as a card
  # in a player's hand. That can't be undone, unlike most moves. See Die for the rolls.

  attr_reader :reveals

  # The cards that both players have seen, in order. Each has the number of the line that
  # says so, where the first line is 1.

  attr_reader :shown

  def initialize
    @lines   = []
    @reveals = 0
    @shown   = []
  end

  def write(*lines)
    @lines.concat(lines)
  end

  def reveal(*lines)
    @reveals += 1

    write(*lines)
  end

  # Remembers which card the latest line is about. It only has the name, and a player might
  # want to know more.

  def show(card)
    @shown << [@lines.size, card]
  end

  # A copy of the lines so far, which can't be changed.

  def lines
    @lines.dup.freeze
  end

  def inspect
    "<Game log with %s lines>" % @lines.size
  end

end
