require "helper"

module CardEventTests
  class NatoTest < Struggle::Test

    def test_stays_in_effect
      game = game_with_event("Nato")

      assert_nil game.hint

      assert_includes game.events_in_effect, "Nato"
      assert_equal %w(Nato), game.removed.map(&:ref)
    end

    # See the tests for those cards for when it's allowed.
    def test_prevented_before_marshall_plan_or_warsaw_pact_formed
      assert_event_prevented Game.new, US, "Nato"
    end

    # The event is half of playing an opponent's card, so has to be accepted even
    # though it does nothing. Otherwise the game would be stuck.
    def test_ussr_can_resolve_event_while_it_is_prevented
      # The USSR has already played the card for operations.
      card_play = Arbitrators::CardPlay.new(player: USSR)
      card_play.previous_card   = "Nato"
      card_play.previous_action = :influence

      game = Game.new
      game.engine.add_work_item card_play

      assert_move_accepted game, USSR, Instructions::PlayCard.new(
        player: USSR, card_ref: "Nato", card_action: :event
      )

      refute_includes game.events_in_effect, "Nato"

      assert_nil game.hint, "The card play should be finished"
    end

    def test_protects_countries_in_europe_that_the_us_controls
      game = game_with_us_controlling "United Kingdom", "Afghanistan"

      take_control game, USSR, "Italy"
      game.countries.find("Spain/Portugal").add_influence(US, 1)

      assert_protected game, "United Kingdom"

      refute_protected game, "Italy"
      refute_protected game, "Spain/Portugal"
      refute_protected game, "Afghanistan"
    end

    def test_us_is_not_restricted
      game = game_with_us_controlling "United Kingdom"

      refute_protected game, "United Kingdom", from: US
    end

    def test_does_not_protect_france_after_de_gaulle_leads_france
      game = game_with_us_controlling "France", "West Germany"

      assert_protected game, "France"

      game.events_in_effect.add "DeGaulleLeadsFrance"

      refute_protected game, "France"
      assert_protected game, "West Germany"
    end

    def test_does_not_protect_west_germany_after_willy_brandt
      game = game_with_us_controlling "France", "West Germany"

      assert_protected game, "West Germany"

      game.events_in_effect.add "WillyBrandt"

      refute_protected game, "West Germany"
      assert_protected game, "France"
    end

    def game_with_us_controlling(*country_names)
      game = game_with_event("Nato")

      country_names.each { |name| take_control(game, US, name) }

      assert_nil game.hint

      game
    end

    def assert_protected(game, country_name, from: USSR)
      [COUP, REALIGNMENT].each do |operation|
        assert protected?(game, country_name, from, operation),
          "#{country_name} should be protected from a #{operation} by the #{from}"
      end
    end

    def refute_protected(game, country_name, from: USSR)
      [COUP, REALIGNMENT].each do |operation|
        refute protected?(game, country_name, from, operation),
          "#{country_name} should allow a #{operation} by the #{from}"
      end
    end

    def protected?(game, country_name, player, operation)
      country = game.countries.find(country_name)

      game.country_protections.protected?(country, player, operation)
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

  end
end
