require "helper"

# See the assumptions about Star Wars in RULINGS.md.

module CardEventTests
  class StarWarsTest < Struggle::Test

    def setup
      @game = game_with_event("StarWars")
      @game.space_race.advance(US)
    end

    # Duck and Cover is worth 1 VP at DEFCON 4.
    def test_us_plays_an_event_from_the_discards
      add_to_discards "DuckAndCover", "Fidel"

      assert_move_accepted @game, US, choose("DuckAndCover")
      assert_nil @game.hint, "Should only be able to choose one card"

      assert_equal 1, @game.victory_track.score
      assert_equal 4, @game.defcon.value

      assert_equal %w(DuckAndCover Fidel), @game.discards.map(&:ref).sort
      assert_equal %w(StarWars),           @game.removed.map(&:ref)
      assert_empty @game.hand(US)
    end

    # Fidel is removed after the event.
    def test_ussr_events_can_be_chosen
      add_to_discards "DuckAndCover", "Fidel"

      assert_move_accepted @game, US, choose("Fidel")

      assert_influence @game, "Cuba", ussr: 3

      assert_equal %w(DuckAndCover),   @game.discards.map(&:ref)
      assert_equal %w(Fidel StarWars), @game.removed.map(&:ref).sort
    end

    # The USSR is the phasing player.
    def test_neutral_events_belong_to_the_us
      add_to_discards "NuclearTestBan"

      assert_move_accepted @game, US, choose("NuclearTestBan")

      assert_equal 3, @game.victory_track.score
    end

    def test_nothing_happens_unless_the_us_is_ahead_on_the_space_race
      @game.space_race.advance(USSR)
      add_to_discards "DuckAndCover"

      assert_nil @game.hint

      assert_equal %w(DuckAndCover StarWars), @game.discards.map(&:ref).sort
      assert_empty @game.removed
    end

    def test_card_has_to_be_played_for_the_event_from_the_discards
      add_to_discards "DuckAndCover", "AsiaScoring"
      give_cards @game, US, "Containment"

      assert_move_rejected @game, US,   choose("AsiaScoring")
      assert_move_rejected @game, US,   choose("Containment")
      assert_move_rejected @game, US,   play_card(US, "DuckAndCover", INFLUENCE)
      assert_move_rejected @game, US,   play_card(US, "DuckAndCover", SPACE)
      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_rejected @game, USSR, play_card(USSR, "DuckAndCover", EVENT)
    end

    def test_still_removed_when_there_is_nothing_to_choose
      add_to_discards "AsiaScoring"

      assert_nil @game.hint

      assert_equal %w(AsiaScoring), @game.discards.map(&:ref)
      assert_equal %w(StarWars),    @game.removed.map(&:ref)
    end

    def test_prevented_events_cannot_be_chosen
      add_to_discards "Nato", "Fidel"
      prevent "Nato"

      assert_move_rejected @game, US, choose("Nato")
      assert_move_accepted @game, US, choose("Fidel")
    end

    # The US could play the card for operations, when the event does nothing. Here it
    # would be a way to avoid choosing a real event.
    def test_prevented_ussr_events_cannot_be_chosen
      add_to_discards "Opec", "Fidel"
      put_in_effect @game, "NorthSeaOil", by: US

      assert_move_rejected @game, US, choose("Opec")
      assert_move_accepted @game, US, choose("Fidel")
    end

    # Otherwise the game would wait for a move that isn't allowed.
    def test_nothing_to_choose_when_every_event_is_prevented
      add_to_discards "Nato"
      prevent "Nato"

      assert_nil @game.hint
    end

    def test_un_intervention_can_be_chosen_with_a_ussr_card_in_hand
      add_to_discards "UnIntervention"
      give_cards @game, US, "Fidel"

      assert_move_accepted @game, US, choose("UnIntervention")
      assert_move_accepted @game, US, play_card(US, "Fidel", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada", 2)

      assert_nil @game.hint
      assert_influence @game, "Cuba"
    end

    def test_un_intervention_cannot_be_chosen_without_a_ussr_card_in_hand
      add_to_discards "UnIntervention"
      give_cards @game, US,   "DuckAndCover"
      give_cards @game, USSR, "Fidel"

      assert_nil @game.hint
    end

    def test_un_intervention_cannot_be_chosen_in_the_headline_phase
      start_headlines ussr: "CapturedNaziScientist"

      add_to_discards "UnIntervention"
      give_cards @game, US, "Fidel"

      choose_headline @game, US, "StarWars"

      assert_nil @game.hint
    end

    # Star Wars is worth more, so goes first.
    def test_defectors_can_be_chosen_to_cancel_the_ussr_headline
      start_headlines ussr: "CapturedNaziScientist"

      add_to_discards "Defectors"
      choose_headline @game, US, "StarWars"

      assert_move_accepted @game, US, choose("Defectors")
      assert_nil @game.hint

      assert_equal 0, @game.space_race.position(USSR)
      assert_equal %w(CapturedNaziScientist Defectors),
        @game.discards.map(&:ref).sort
    end

    # DEFCON is still the responsibility of the USSR in its own action round.
    def test_ussr_can_lose_by_playing_it
      @game = Game.new
      @game.space_race.advance(US)
      @game.defcon.set(2)

      add_to_discards "DuckAndCover"
      start_action_round @game, USSR, holding: %w(StarWars)

      assert_move_accepted @game, USSR, play_card(USSR, "StarWars", EVENT)
      assert_move_accepted @game, US,   choose("DuckAndCover")

      assert_nil @game.hint
      assert_equal US, @game.victory.winner
    end

    def choose(card_ref)
      play_card(US, card_ref, EVENT)
    end

    def add_to_discards(*card_refs)
      card_refs.each do |card_ref|
        @game.discards << @game.cards.find_by_ref(card_ref)
      end
    end

    def prevent(card_ref)
      @game.engine.add_work_item Instructions::PreventPlayOfEvent.new(
        card_ref: card_ref, reason: "Because."
      )
    end

    def start_headlines(ussr:)
      @game = Game.new
      @game.space_race.advance(US)
      @game.engine.add_work_item Instructions::HeadlinePhase.new

      choose_headline @game, USSR, ussr
    end

  end
end
