require "set"

#
# Tracks events in effect. Emulates the 'events in effect' box
# that was present on the board for the first edition printing.
#
# The game has two of these. Game#events_in_effect is for events that last until
# they are cancelled, usually for the rest of the game. Game#events_this_turn is
# emptied at the end of every turn. An event that does both goes in both.
#

class EventsInEffect

  include Enumerable

  def initialize(events = [])
    @events = Set.new(events)
  end

  def add(event)
    @events.add event
  end

  def remove(event)
    @events.delete event
  end

  def clear
    @events.clear
  end

  def each(&block)
    @events.each(&block)
  end

end

