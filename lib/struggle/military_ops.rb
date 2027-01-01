class MilitaryOps

  def initialize
    reset
  end

  def increment(player, amount)
    @ops[player] = [@ops[player] + amount, 5].min
  end

  def value(player)
    @ops[player]
  end

  def reset
    @ops = { US => 0, USSR => 0 }
  end

  # How many more the player needed. One is required for each level of DEFCON.

  def shortfall(player, defcon)
    [defcon.value - value(player), 0].max
  end

  # Each player gets a point for every one that their opponent is short. Only the
  # difference is awarded, or nil if there isn't one.

  def calculate_vp(defcon)
    difference = shortfall(USSR, defcon) - shortfall(US, defcon)

    return if difference.zero?

    VictoryPointResult.new(difference.positive? ? US : USSR, difference.abs)
  end

  VictoryPointResult = Struct.new(:player, :vp)
end
