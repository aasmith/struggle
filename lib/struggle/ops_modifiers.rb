# Finds the modifiers that apply when a player conducts operations, from the
# events that affect them this turn.
#
# This should always be the player who is conducting the operations, even when
# their opponent played the card. See Operation Points in DESIGN.md.

class OpsModifiers

  EVENTS = {
    "BrezhnevDoctrine" => OpsModifier.new(amount: 1),
    "Containment"      => OpsModifier.new(amount: 1),
    "RedScarePurge"    => OpsModifier.new(amount: -1),
    "VietnamRevolts"   => OpsModifier.new(amount: 1, region: SoutheastAsia),
  }

  def initialize(events_this_turn)
    @events_this_turn = events_this_turn
  end

  def for(player)
    EVENTS.values_at(*@events_this_turn.affecting(player)).compact
  end

end
