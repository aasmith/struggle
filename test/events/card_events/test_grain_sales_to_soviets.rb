require "helper"

# See the assumptions about Grain Sales to Soviets in RULINGS.md.

module CardEventTests
  class GrainSalesToSovietsTest < Struggle::Test

    def setup
      # Never rolls low enough to advance in the space race.
      @game = game_with_event("GrainSalesToSoviets", die: OneSidedDie.new(6))
    end

    # Duck and Cover is worth 1 VP at DEFCON 4.
    def test_us_can_play_the_card_for_the_event
      give_cards @game, USSR, "DuckAndCover"

      assert_move_accepted @game, US, play("DuckAndCover", EVENT)
      assert_nil @game.hint

      assert_equal 1, @game.victory_track.score
      assert_empty @game.hand(USSR)
      assert_equal %w(DuckAndCover GrainSalesToSoviets), discards
    end

    # The USSR is the phasing player.
    def test_neutral_events_belong_to_the_us
      give_cards @game, USSR, "NuclearTestBan"

      assert_move_accepted @game, US, play("NuclearTestBan", EVENT)

      assert_equal 3, @game.victory_track.score
    end

    def test_us_can_play_the_card_for_operations
      give_cards @game, USSR, "NuclearTestBan"

      assert_move_accepted @game, US, play("NuclearTestBan", INFLUENCE)

      4.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score
      assert_empty @game.hand(USSR)
    end

    # As usual, a USSR card has to be used for both, in either order.
    def test_ussr_event_also_happens
      [[INFLUENCE, EVENT], [EVENT, INFLUENCE]].each do |card_actions|
        @game = game_with_event("GrainSalesToSoviets")
        give_cards @game, USSR, "Fidel"

        card_actions.each do |card_action|
          assert_move_accepted @game, US, play("Fidel", card_action)

          if card_action == INFLUENCE
            assert_move_accepted @game, US, add_influence(US, "Canada", 2)
          end

          assert_move_rejected @game, US, Instructions::Noop.new
        end

        assert_nil @game.hint
        assert_influence @game, "Cuba", ussr: 3
      end
    end

    def test_us_can_space_the_card
      give_cards @game, USSR, "Fidel"

      assert_move_accepted @game, US, play("Fidel", SPACE)
      assert_nil @game.hint

      assert_equal 1, @game.space_race.attempts(US)
      assert_influence @game, "Cuba"
      assert_empty @game.hand(USSR)
    end

    def test_us_cannot_space_the_card_without_an_attempt_left
      give_cards @game, USSR, "Fidel"
      @game.space_race.attempt(US)

      assert_move_rejected @game, US, play("Fidel", SPACE)
    end

    def test_scoring_card_can_only_be_played_for_the_event
      give_cards @game, USSR, "AsiaScoring"

      assert_move_rejected @game, US, play("AsiaScoring", INFLUENCE)
      assert_move_accepted @game, US, play("AsiaScoring", EVENT)
    end

    def test_prevented_event_cannot_be_played
      give_cards @game, USSR, "Nato"

      assert_move_rejected @game, US, play("Nato", EVENT)
      assert_move_accepted @game, US, play("Nato", INFLUENCE)
    end

    # The same seed always draws the same card, so that a game can be repeated.
    def test_card_is_drawn_using_the_random_numbers_of_the_game
      cards = %w(Fidel Nasser Comecon Blockade Decolonization)

      drawn = 1.upto(5).map do |seed|
        Array.new(2) do
          game = game_with_event("GrainSalesToSoviets", rng: Random.new(seed))
          give_cards game, USSR, *cards

          game.hint.card_ref
        end
      end

      drawn.each { |first, second| assert_equal first, second }
    end

    # Even though the US has another card that it could play.
    def test_us_can_return_the_card_and_use_two_ops
      give_cards @game, USSR, "Fidel"
      give_cards @game, US,   "Nasser"

      assert_move_accepted @game, US, Instructions::Noop.new
      assert_equal %w(Fidel), @game.hand(USSR).map(&:ref)

      assert_us_has_free_move worth: 2
      assert_equal %w(GrainSalesToSoviets), discards
    end

    def test_us_uses_two_ops_when_the_ussr_has_no_cards
      assert_us_has_free_move worth: 2
    end

    def test_operations_are_modified
      put_in_effect @game, "Containment", by: US

      assert_us_has_free_move worth: 3
    end

    # See Ruling #6.
    def test_grain_sales_cannot_be_spaced_after_returning_the_card
      give_cards @game, USSR, "Fidel"

      assert_move_accepted @game, US, Instructions::Noop.new
      assert_move_rejected @game, US, play("GrainSalesToSoviets", SPACE)
    end

    def test_only_the_us_can_play_the_card_that_was_drawn
      cards = %w(DuckAndCover Containment NuclearTestBan)

      give_cards @game, USSR, *cards
      give_cards @game, US,   "Comecon"

      drawn = @game.hint.card_ref

      [*cards - [drawn], "Comecon", "TheChinaCard"].each do |card_ref|
        assert_move_rejected @game, US, play(card_ref, INFLUENCE)
      end

      assert_move_rejected @game, USSR, play_card(USSR, drawn, INFLUENCE)
      assert_move_rejected @game, USSR, Instructions::Noop.new

      assert_move_accepted @game, US, play(drawn, INFLUENCE)
      assert_equal cards - [drawn], @game.hand(USSR).map(&:ref)
    end

    def test_un_intervention_uses_a_ussr_card_from_the_us_hand
      give_cards @game, USSR, "UnIntervention"
      give_cards @game, US,   "Fidel"

      assert_move_accepted @game, US, play("UnIntervention", EVENT)
      assert_move_accepted @game, US, play("Fidel", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada", 2)

      assert_nil @game.hint
      assert_influence @game, "Cuba"
    end

    def test_un_intervention_needs_a_ussr_card_for_the_event
      give_cards @game, USSR, "UnIntervention"

      assert_move_rejected @game, US, play("UnIntervention", EVENT)
      assert_move_accepted @game, US, play("UnIntervention", INFLUENCE)
    end

    # Grain Sales is worth more, so goes first.
    def test_un_intervention_cannot_be_used_for_the_event_in_the_headline_phase
      @game = Game.new
      @game.engine.add_work_item Instructions::HeadlinePhase.new

      choose_headline @game, USSR, "CapturedNaziScientist"

      give_cards @game, USSR, "UnIntervention"
      give_cards @game, US,   "Fidel"

      choose_headline @game, US, "GrainSalesToSoviets"

      assert_move_rejected @game, US, play("UnIntervention", EVENT)
      assert_move_accepted @game, US, play("UnIntervention", INFLUENCE)
    end

    # UN Intervention can also be in the US hand. It cancels the event of the drawn
    # card, so Fidel is discarded instead of removed.
    def test_us_can_use_their_own_un_intervention_with_the_drawn_card
      draw_with_un_intervention "Fidel"

      assert_move_accepted @game, US, play("UnIntervention", EVENT)
      assert_move_accepted @game, US, play("Fidel", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada", 2)

      assert_nil @game.hint
      assert_influence @game, "Cuba"

      assert_empty @game.hand(US)
      assert_empty @game.hand(USSR)
      assert_equal %w(Fidel GrainSalesToSoviets UnIntervention), discards
    end

    def test_un_intervention_cannot_be_used_with_another_card_instead
      draw_with_un_intervention "Fidel", also_holding: "Nasser"

      assert_move_accepted @game, US, play("UnIntervention", EVENT)

      assert_move_rejected @game, US, play("Nasser", INFLUENCE)
      assert_move_rejected @game, US, discard(US, "Nasser")
      assert_move_accepted @game, US, discard(US, "Fidel")

      assert_nil @game.hint
      assert_equal %w(Nasser), @game.hand(US).map(&:ref)
    end

    # There has to be a USSR event to cancel.
    def test_un_intervention_cannot_be_used_when_the_drawn_card_is_not_a_ussr_card
      %w(DuckAndCover NuclearTestBan).each do |card_ref|
        draw_with_un_intervention card_ref, also_holding: "Nasser"

        assert_move_rejected @game, US, play("UnIntervention", EVENT)
      end
    end

    def test_un_intervention_cannot_be_used_once_the_drawn_card_is_played
      draw_with_un_intervention "Fidel"

      assert_move_accepted @game, US, play("Fidel", EVENT)
      assert_move_rejected @game, US, play("UnIntervention", EVENT)
    end

    def test_only_un_intervention_can_be_played_from_the_us_hand
      draw_with_un_intervention "Fidel", also_holding: %w(PanamaCanalReturned)

      assert_move_rejected @game, US, play("PanamaCanalReturned", EVENT)
      assert_move_rejected @game, US, discard(US, "PanamaCanalReturned")
    end

    def test_us_has_to_be_holding_un_intervention
      @game = Game.new
      give_cards @game, USSR, "Fidel"
      start_action_round @game, US, holding: %w(GrainSalesToSoviets)

      assert_move_accepted @game, US, play("GrainSalesToSoviets", EVENT)
      assert_move_rejected @game, US, play("UnIntervention", EVENT)
    end

    def test_ussr_cannot_play_un_intervention_for_the_us
      draw_with_un_intervention "Fidel"

      assert_move_rejected @game, USSR, play("UnIntervention", EVENT)
      assert_move_rejected @game, USSR, play_card(USSR, "UnIntervention", EVENT)
    end

    def test_un_intervention_is_only_used_for_the_event
      draw_with_un_intervention "Fidel"

      assert_move_rejected @game, US, play("UnIntervention", INFLUENCE)
    end

    def test_us_cannot_use_their_own_un_intervention_in_the_headline_phase
      @game = Game.new
      @game.engine.add_work_item Instructions::HeadlinePhase.new

      choose_headline @game, USSR, "CapturedNaziScientist"

      give_cards @game, USSR, "Fidel"
      give_cards @game, US,   "UnIntervention"

      choose_headline @game, US, "GrainSalesToSoviets"

      assert_move_rejected @game, US, play("UnIntervention", EVENT)
      assert_move_accepted @game, US, play("Fidel", INFLUENCE)
    end

    # In a US action round, with UN Intervention in the US hand.
    def draw_with_un_intervention(card_ref, also_holding: [])
      @game = Game.new
      give_cards @game, USSR, card_ref

      start_action_round @game, US,
        holding: ["GrainSalesToSoviets", "UnIntervention", *also_holding]

      assert_move_accepted @game, US, play("GrainSalesToSoviets", EVENT)
    end

    def test_ussr_uses_the_operations_after_the_event
      @game = Game.new
      start_action_round @game, USSR, holding: %w(GrainSalesToSoviets Fidel)

      assert_move_accepted @game, USSR,
        play_card(USSR, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, play("Fidel", SPACE)

      assert_move_accepted @game, USSR,
        play_card(USSR, "GrainSalesToSoviets", INFLUENCE)

      assert_move_accepted @game, USSR, add_influence(USSR, "Finland", 2)

      assert_nil @game.hint
      assert_equal %w(Fidel GrainSalesToSoviets), discards
    end

    # DEFCON is still the responsibility of the USSR in its own action round.
    def test_ussr_can_lose_by_playing_it
      @game = Game.new
      @game.defcon.set(2)
      start_action_round @game, USSR,
        holding: %w(GrainSalesToSoviets DuckAndCover)

      assert_move_accepted @game, USSR,
        play_card(USSR, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, play("DuckAndCover", EVENT)

      assert_nil @game.hint
      assert_equal US, @game.victory.winner
    end

    def play(card_ref, card_action)
      play_card(US, card_ref, card_action)
    end

    def discards
      @game.discards.map(&:ref).sort
    end

    def assert_us_has_free_move(worth:)
      assert_move_accepted @game, US, Instructions::FreeMove.new(
        player: US, operation: :influence
      )

      assert_move_rejected @game, US, add_influence(US, "Canada", worth + 1)
      assert_move_accepted @game, US, add_influence(US, "Canada", worth)

      assert_nil @game.hint
    end

  end
end
