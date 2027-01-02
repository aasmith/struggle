#
# Tracks events in effect. Emulates the 'events in effect' box
# that was present on the board for the first edition printing.
#
# These last until they are cancelled, usually for the rest of the game. See
# EventsThisTurn for those that end with the turn. An event that does both goes
# in both.
#

class EventsInEffect

  include Enumerable

  def initialize(events = [])
    @events = {}

    events.each { |event| add event }
  end

  # An event can have a +modifier+, which describes what it changes. The +effect+ says the
  # same in words, for the players.
  def add(event, modifier = nil, effect: nil)
    @events[event] = Event.new(modifier, effect)
  end

  def remove(event)
    @events.delete event
  end

  def each(&block)
    @events.each_key(&block)
  end

  # The modifiers of the given +type+.
  def modifiers(type)
    @events.values.map(&:modifier).grep(type)
  end

  # What each event does, in words.
  def effects
    @events.transform_values(&:effect)
  end

  Event = Struct.new(:modifier, :effect)

end

