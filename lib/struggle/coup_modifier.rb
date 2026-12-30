# Changes what happens when a player attempts a coup. Applies everywhere, unless
# it is limited to some +regions+.
#
# The +amount+ is added to the die roll. If +affects_defcon+ is false, then the
# coup never does, even in a battleground.
#
# If there is a +loses_game_because+, then the player loses the game by attempting
# the coup. It is the reason to give, such as the name of the event.

class CoupModifier

  attr_reader :amount, :regions, :affects_defcon, :loses_game_because

  alias affects_defcon? affects_defcon

  def initialize(amount: 0, regions: nil, affects_defcon: true,
                 loses_game_because: nil)

    @amount = amount
    @regions = regions
    @affects_defcon = affects_defcon
    @loses_game_because = loses_game_because
  end

  def applies_to?(country)
    regions.nil? || regions.any? { |region| country.in?(region) }
  end

end
