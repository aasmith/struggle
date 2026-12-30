require "helper"

class PreventedEventsTest < Struggle::Test

  def setup
    @events_in_effect = EventsInEffect.new
    @prevented_events = PreventedEvents.new(TEST_CARDS, @events_in_effect)
  end

  def test_card_that_needs_another_event_first
    assert_prevented "Nato",
      "NATO needs the event of Marshall Plan or Warsaw Pact Formed first."

    assert_prevented "Solidarity",
      "Solidarity needs the event of John Paul II Elected Pope first."
  end

  def test_only_needs_one_of_the_events
    @events_in_effect.add "WarsawPactFormed"

    refute_prevented "Nato"
  end

  def test_card_that_another_event_prevents
    refute_prevented "Opec"

    @events_in_effect.add "NorthSeaOil"

    assert_prevented "Opec", "The event of OPEC is prevented by North Sea Oil."
  end

  def test_most_cards_are_never_prevented
    refute_prevented "Fidel"
  end

  def assert_prevented(card_ref, reason)
    card = TEST_CARDS.find_by_ref(card_ref)

    assert_includes @prevented_events, card
    assert_equal reason, @prevented_events.reason(card)
  end

  def refute_prevented(card_ref)
    card = TEST_CARDS.find_by_ref(card_ref)

    refute_includes @prevented_events, card
    assert_nil @prevented_events.reason(card)
  end

end
