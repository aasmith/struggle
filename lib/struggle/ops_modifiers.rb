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

  # How much is a card worth to the player? This is for events that need a card of
  # a certain value, see 7.4.2.
  #
  # Scoring cards are never worth any operations, but an OpsCounter would make
  # them worth at least one.

  def value(card, player)
    return 0 if card.scoring?

    card.ops_counter(self.for(player)).base_value
  end

end
