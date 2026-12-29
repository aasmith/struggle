# Prevents a player from using operations to place influence in a region. They
# can still add influence there in other ways, such as an event or a coup.

class InfluenceRestriction

  attr_reader :region_name

  def initialize(region_name:)
    @region_name = region_name
  end

  def restricts?(country)
    country.in?(region_name)
  end

end
