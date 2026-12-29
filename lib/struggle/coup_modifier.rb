# Changes the die roll when a player attempts a coup. Applies everywhere, unless
# it is limited to some +regions+.

class CoupModifier

  attr_reader :amount, :regions

  def initialize(amount:, regions: nil)
    @amount = amount
    @regions = regions
  end

  def applies_to?(country)
    regions.nil? || regions.any? { |region| country.in?(region) }
  end

end
