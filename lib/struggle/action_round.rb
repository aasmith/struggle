# ActionRound simulates the "Action Round Track" on the board, specifically
# the location of the Current Player marker. It can be incremented, or reset
# back to the start.

class ActionRound

  # The number of action rounds in this turn, without any extra ones.
  attr_accessor :total

  def initialize
    @round = nil
    @total = nil
  end

  def advance
    @round += 1
  end

  def reset
    @round = 1
  end

  alias start reset

  def number
    @round
  end

  # How many are left this turn, including the current one?
  def left
    [total - number + 1, 0].max
  end

end
