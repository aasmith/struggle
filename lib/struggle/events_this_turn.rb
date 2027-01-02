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
  #
  # An event can have a +modifier+, which describes what it changes for the
  # player. The +effect+ says the same in words.
  def add(card_ref, player, modifier = nil, effect: nil)
    @events << Event.new(card_ref, player, modifier, effect)
  end

  # Removes an event completely, for both players.
  def remove(card_ref)
    @events.reject! { |event| event.card_ref == card_ref }
  end

  # The events that affect +player+, listed once for each time they were played.
  def affecting(player)
    select(player).map(&:card_ref)
  end

  # As above, but each one comes with its modifier, or nil if it doesn't have one.
  def details(player)
    select(player).map { |event| [event.card_ref, event.modifier] }
  end

  # As above, but with what each one does, in words.
  def effects(player)
    select(player).map { |event| [event.card_ref, event.effect] }
  end

  # The modifiers of the given +type+ that affect +player+.
  def modifiers(player, type)
    select(player).map(&:modifier).grep(type)
  end

  def clear
    @events.clear
  end

  Event = Struct.new(:card_ref, :player, :modifier, :effect)

  private

  def select(player)
    @events.select { |event| event.player == player }
  end

end
