require "helper"

class CoupModifierTest < Struggle::Test

  # An event only says what it changes, so the rest has to be left as it is.
  def test_changes_nothing_by_default
    modifier = CoupModifier.new

    assert_equal 0, modifier.amount
    assert modifier.affects_defcon?
    assert_nil modifier.loses_game_because

    assert modifier.applies_to?(country("Panama"))
    assert modifier.applies_to?(country("Italy"))
  end

  def test_can_be_limited_to_some_regions
    modifier = CoupModifier.new(regions: [CentralAmerica, SouthAmerica])

    assert modifier.applies_to?(country("Panama"))
    assert modifier.applies_to?(country("Chile"))
    refute modifier.applies_to?(country("Italy"))
  end

  def country(name)
    Countries.new(COUNTRY_DATA).find(name)
  end

end
