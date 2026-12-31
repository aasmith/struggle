require "helper"

# See the assumptions about UN Intervention in RULINGS.md.

module CardEventTests
  class UnInterventionTest < Struggle::Test

    def setup
      @game = Game.new
    end

    # Comecon would be removed if its event had happened, instead of discarded.
    def test_uses_the_operations_of_an_opponents_card_without_its_event
      play_un_intervention US, with: "Comecon"

      assert_move_accepted @game, US, play_card(US, "Comecon", INFLUENCE)

      3.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

      assert_nil @game.hint, "The action round should be over"

      assert_influence @game, "Poland"
      assert_equal %w(Comecon UnIntervention), @game.discards.map(&:ref).sort
      assert_empty @game.removed
      assert_empty @game.hand(US)
    end

    def test_operations_are_modified
      put_in_effect @game, "Containment", by: US
      play_un_intervention US, with: "Comecon"

      assert_move_accepted @game, US, play_card(US, "Comecon", INFLUENCE)

      4.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

      assert_nil @game.hint, "Should be worth 4 ops"
    end

    def test_can_be_used_for_a_coup
      @game.countries.find("Iran").add_influence(USSR, 1)
      play_un_intervention US, with: "Comecon"

      assert_move_accepted @game, US, play_card(US, "Comecon", COUP)
      assert_move_accepted @game, US, Instructions::Coup.new(
        player: US, country_name: "Iran"
      )

      assert_equal 3, @game.military_ops.value(US)
      assert_nil @game.hint
    end

    # There is nowhere to coup or realign on an empty board.
    def test_operations_must_be_possible
      play_un_intervention US, with: "Comecon"

      assert_move_rejected @game, US, play_card(US, "Comecon", COUP)
      assert_move_rejected @game, US, play_card(US, "Comecon", REALIGNMENT)
    end

    # Comecon is worth enough for the first space.
    def test_cannot_be_used_for_the_event_or_the_space_race
      play_un_intervention US, with: "Comecon"

      assert_move_rejected @game, US, play_card(US, "Comecon", EVENT)
      assert_move_rejected @game, US, play_card(US, "Comecon", SPACE)
    end

    def test_only_works_with_an_opponents_card_from_the_hand
      play_un_intervention US, with: %w(Comecon DuckAndCover NuclearTestBan)

      %w(DuckAndCover NuclearTestBan TheChinaCard Fidel).each do |card_ref|
        assert_move_rejected @game, US, play_card(US, card_ref, INFLUENCE)
        assert_move_rejected @game, US, discard(US, card_ref)
      end
    end

    def test_opponent_cannot_choose_what_happens
      play_un_intervention US, with: "Comecon"

      assert_move_rejected @game, USSR, play_card(US, "Comecon", INFLUENCE)
      assert_move_rejected @game, USSR, play_card(USSR, "Comecon", INFLUENCE)
      assert_move_rejected @game, USSR, discard(USSR, "Comecon")
    end

    def test_operations_are_optional
      play_un_intervention US, with: %w(Comecon Fidel)

      assert_move_rejected @game, US, Instructions::Noop.new
      assert_move_accepted @game, US, discard(US, "Comecon")

      assert_nil @game.hint, "The action round should be over"

      assert_equal %w(Comecon UnIntervention), @game.discards.map(&:ref).sort
      assert_equal %w(Fidel), @game.hand(US).map(&:ref)
    end

    # It can still be played for operations.
    def test_event_needs_an_opponents_card
      start_action_round @game, US,
        holding: %w(UnIntervention DuckAndCover NuclearTestBan AsiaScoring)

      assert_move_rejected @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, play_card(US, "UnIntervention", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada")

      assert_nil @game.hint
    end

    # The US would gain 1 VP if the event happened in a USSR action round.
    def test_ussr_can_play_defectors_safely
      play_un_intervention USSR, with: "Defectors"

      assert_move_accepted @game, USSR, play_card(USSR, "Defectors", INFLUENCE)

      assert_equal 0, @game.victory_track.score
    end

    def play_un_intervention(player, with:)
      start_action_round @game, player, holding: ["UnIntervention", *with]

      assert_move_accepted @game, player,
        play_card(player, "UnIntervention", EVENT)
    end

  end
end
