class Deck
  # How many cards have been drawn, over the whole game.
  attr_reader :drawn

  attr_writer :rng

  def initialize(rng = Random.new)
    @rng = rng
    @cards = []
    @drawn = 0
  end

  def draw
    raise EmptyDeckError if @cards.empty?

    @drawn += 1
    @cards.pop
  end

  def add(more)
    @cards.push(*more)
    @cards.shuffle!(random: @rng)

    nil # Don't leak the order of cards
  end

  def empty?
    @cards.empty?
  end

  def size
    @cards.size
  end

  def inspect
    "<Deck with #{size} cards>"
  end

  EmptyDeckError = Class.new(RuntimeError)
end
