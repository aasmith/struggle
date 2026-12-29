# Tracks events that only have an effect until the end of the turn, along with
# the player that each one affects. See EventsInEffect for those that last
# longer.
#
# An event is counted every time it is played, as some effects accumulate.

class EventsThisTurn

  def initialize
    @events = []
  end

  # The affected +player+ isn't always the one who played the card. For example,
  # Red Scare/Purge affects their opponent.
  def add(card_ref, player)
    @events << Event.new(card_ref, player)
  end

  # The events that affect +player+, listed once for each time they were played.
  def affecting(player)
    @events.select { |event| event.player == player }.map(&:card_ref)
  end

  def clear
    @events.clear
  end

  Event = Struct.new(:card_ref, :player)

end
