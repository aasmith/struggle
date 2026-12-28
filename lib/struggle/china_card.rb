##
# Represents the current state of the china card with regard to ownership
# and playability.
#
# The china card is never part of a player's hand. It is something that they
# either have access to, or not. This means that events that look at, take from,
# or discard from a hand do not affect it.
#
class ChinaCard
  attr_accessor :holder, :playable

  def initialize
    @holder = USSR
    @playable = true
  end

  def flip_up
    @playable = true
  end

  def use
    @playable = false
  end

  def playable?
    @playable
  end

  def transfer(superpower = holder.opponent)
    @holder = superpower
  end

  def transfer_ready_for_play(superpower = holder.opponent)
    transfer(superpower)
    flip_up
  end

  def playable_by?(player)
    playable? && holder == player
  end
end
