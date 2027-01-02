class Die

  NUMBERS = [*1..6]

  # How many times it has been rolled.
  attr_reader :rolls

  attr_writer :rng

  def initialize(rng)
    @rng   = rng
    @rolls = 0
  end

  def roll
    @rolls += 1

    NUMBERS.sample(random: @rng)
  end

end

