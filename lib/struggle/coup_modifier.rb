# Changes what happens when a player attempts a coup. Applies everywhere, unless
# it is limited to some +regions+.
#
# The +amount+ is added to the die roll. If +affects_defcon+ is false, then the
# coup never does, even in a battleground.

class CoupModifier

  attr_reader :amount, :regions, :affects_defcon

  alias affects_defcon? affects_defcon

  def initialize(amount: 0, regions: nil, affects_defcon: true)
    @amount = amount
    @regions = regions
    @affects_defcon = affects_defcon
  end

  def applies_to?(country)
    regions.nil? || regions.any? { |region| country.in?(region) }
  end

end
