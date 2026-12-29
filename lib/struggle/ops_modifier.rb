# Changes the value of a card that is used for operations. If there is a
# +region+ then it only does so when all of the points are spent there.

class OpsModifier

  attr_reader :amount, :region

  def initialize(amount:, region: nil)
    @amount = amount
    @region = region
  end

  def conditional?
    !unconditional?
  end

  def unconditional?
    region.nil?
  end

  # Does the modifier apply when points are spent in all of these countries?

  def qualifies?(countries)
    unconditional? || countries.all? { |country| country.in?(region) }
  end

end
