require "helper"

require "struggle/game"

# Basic catch-all tests for events.
class EventsTest < Struggle::Test

  def setup
    # Events can be injected with anything.
    @game = Game.new
  end

  CARD_DUMPERS = [
    Instructions::Discard,
    Instructions::Remove,
    Instructions::Limbo,
  ]

  def test_all_cards_have_an_event
    missing = TEST_CARDS.map(&:ref).reject do |ref|
      Events::CardEvents.const_defined?(ref, false)
    end

    assert_empty missing
  end

  # Only removed when the event has an effect, which it doesn't on an empty board
  # at DEFCON 5. Otherwise they are discarded. All of them have tests for this.
  CONDITIONALLY_REMOVED = %w(KitchenDebates StarWars Wargames)

  def test_all_events_dump_card
    each_event do |name, instructions|

      *_, last = instructions

      # The last instruction should probably be some kind of card dump
      # of the card that triggered the event.
      #
      # This wont always be true...

      assert_includes CARD_DUMPERS, last.class

      assert_equal name, last.card_ref, "Event should dump own card"
    end
  end

  def test_all_events_dump_card_in_the_right_pile
    wrong = []

    each_event do |name, instructions|
      next if CONDITIONALLY_REMOVED.include?(name)

      removed = Instructions::Remove === instructions.last

      if TEST_CARDS.find_by_ref(name).remove_after_event
        wrong << "#{name} should be removed"   unless removed
      else
        wrong << "#{name} should be discarded" if removed
      end
    end

    assert_empty wrong
  end

  # Yields the name of each event, and its instructions.
  def each_event
    Events::CardEvents.constants.each do |event_class_name|

      event_class = Events::CardEvents.const_get(event_class_name)

      event = event_class.new
      @game.injector.inject(event)

      instructions = event.action

      # Nothing happens if the event is prevented, such as NATO at the start of a
      # game. The China Card doesn't have an event.
      next if instructions.empty?

      yield event_class_name.to_s, instructions
    end
  end
end
