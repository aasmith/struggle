require "helper"

class OpsModifiersTest < Struggle::Test

  def setup
    @events = EventsThisTurn.new
    @ops_modifiers = OpsModifiers.new(@events)
  end

  def test_value_of_a_card
    assert_equal 2, value("Fidel")

    @events.add "Containment", US, OpsModifier.new(amount: 1)

    assert_equal 3, value("Fidel")
  end

  # Otherwise they would be worth at least 1, like any other card.
  def test_scoring_cards_are_never_worth_anything
    assert_equal 0, value("AsiaScoring")

    @events.add "Containment", US, OpsModifier.new(amount: 1)

    assert_equal 0, value("AsiaScoring")
  end

  def test_modifier_without_a_region_applies_everywhere
    modifier = OpsModifier.new(amount: 1)

    assert modifier.qualifies?([country("Italy"), country("Thailand")])
  end

  def test_modifier_with_a_region_needs_every_country_to_be_in_it
    modifier = OpsModifier.new(amount: 1, region: SoutheastAsia)

    assert modifier.qualifies?([country("Vietnam"), country("Thailand")])
    refute modifier.qualifies?([country("Italy"),   country("Thailand")])
  end

  def value(card_ref)
    @ops_modifiers.value(TEST_CARDS.find_by_ref(card_ref), US)
  end

  def country(name)
    Countries.new(COUNTRY_DATA).find(name)
  end

end
