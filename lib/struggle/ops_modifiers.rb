# Finds the modifiers that apply when a player conducts operations this turn.
# See OpsCounter for how they are combined.
#
# This should always be the player who is conducting the operations, even when
# their opponent played the card. See Operation Points in DESIGN.md.

class OpsModifiers

  def initialize(events_this_turn)
    @events_this_turn = events_this_turn
  end

  def for(player)
    @events_this_turn.modifiers(player, OpsModifier)
  end

end
