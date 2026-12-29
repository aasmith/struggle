# Finds how much to add to a player's die roll, from the modifiers that affect
# them this turn.
#
# There is no minimum or maximum for a modified roll. See Ruling #4a.

class DieRollModifiers

  def initialize(events_this_turn)
    @events_this_turn = events_this_turn
  end

  def for_coup(player, country)
    @events_this_turn.modifiers(player, CoupModifier).
      select { |modifier| modifier.applies_to?(country) }.
      sum(&:amount)
  end

  def for_realignment(player)
    @events_this_turn.modifiers(player, RealignmentModifier).sum(&:amount)
  end

end
