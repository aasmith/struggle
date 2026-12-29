require "helper"

module CardEventTests
  class NatoTest < Struggle::Test

    def setup
      @event = Events::CardEvents::Nato.new
      @event.events_in_effect = EventsInEffect.new
    end

    def test_event_happens_when_marshall_plan_in_effect
      @event.events_in_effect.add "MarshallPlan"

      assert_nato_event @event.action
    end

    def test_event_happens_when_warsaw_pact_formed_in_effect
      @event.events_in_effect.add "WarsawPactFormed"

      assert_nato_event @event.action
    end

    def test_event_happens_when_both_events_in_effect
      @event.events_in_effect.add "MarshallPlan"
      @event.events_in_effect.add "WarsawPactFormed"

      assert_nato_event @event.action
    end

    def test_event_not_triggered_when_neither_events_in_effect
      assert_empty @event.action
    end

    def test_ussr_can_resolve_event_while_it_is_prevented
      # The USSR has already played the card for operations.
      card_play = Arbitrators::CardPlay.new(player: USSR)
      card_play.previous_card   = "Nato"
      card_play.previous_action = :influence

      game = Game.new

      game.engine.add_work_item(
        Instructions::PreventPlayOfEvent.new(card_ref: "Nato", reason: "Test"),
        card_play
      )

      assert_move_accepted game, USSR, Instructions::PlayCard.new(
        player: USSR, card_ref: "Nato", card_action: :event
      )

      refute_includes game.events_in_effect, "Nato"

      assert_nil game.hint, "The card play should be finished"
    end

    def test_ussr_needs_an_unprotected_country_to_coup_or_realign
      game = game_with_nato

      assert_move_rejected game, USSR, play_card(:coup)
      assert_move_rejected game, USSR, play_card(:realignment)

      # Not in Europe, so isn't protected
      game.countries.find("Honduras").add_influence(US, 1)

      assert_move_accepted game, USSR, play_card(:coup)
    end

    def test_protected_country_cannot_be_reached_by_another_name
      game = game_with_nato
      game.countries.find("Honduras").add_influence(US, 1)

      assert_move_accepted game, USSR, play_card(:coup)

      ["Italy", "italy", "Ital"].each do |name|
        assert_move_rejected game, USSR, coup(name)
      end

      # The game should still be waiting for a country.
      assert_move_accepted game, USSR, coup("Honduras")
    end

    def coup(country_name)
      Instructions::Coup.new(player: USSR, country_name: country_name)
    end

    def test_realignment_finishes_when_only_protected_countries_remain
      game = game_with_nato(die: ProgrammedDie.new(6, 1))
      game.countries.find("Honduras").add_influence(US, 1)

      # Has 2 ops, only one is needed.
      assert_move_accepted game, USSR, play_card(:realignment)

      assert_move_accepted game, USSR, Instructions::Realignment.new(
        player: USSR, country_name: "Honduras"
      )

      assert_nil game.hint, "The only US influence left is protected"
    end

    # The USSR is about to play a card while NATO is in effect, and the US
    # controls Italy.
    def game_with_nato(**args)
      game = Game.new(**args)
      game.events_in_effect.add "MarshallPlan"
      game.hands.add(USSR, game.cards.find_by_ref("Decolonization"))

      take_control(game, US, "Italy")

      game.engine.add_work_item(
        Events::CardEvents::Nato.new,
        Arbitrators::CardPlay.new(player: USSR)
      )

      game
    end

    def play_card(card_action)
      Instructions::PlayCard.new(
        player: USSR, card_ref: "Decolonization", card_action: card_action
      )
    end

    def assert_nato_event instructions
      refute_empty instructions, "There should be instructions for the event"

      add_permission_modifier, place_in_effect, remove_from_play = *instructions

      assert_permission_added "Nato", add_permission_modifier
      assert_placed_in_effect "Nato", place_in_effect
      assert_removed_from_play "Nato", remove_from_play
    end
  end
end
