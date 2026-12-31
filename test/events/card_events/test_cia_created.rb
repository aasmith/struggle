require "helper"

# Lone Gunman is the same event, but for the other player.

module CardEventTests
  class CiaCreatedTest < Struggle::Test

    def setup
      @game = game_with_event("CiaCreated")
    end

    def test_ussr_hand_is_revealed_first
      give_cards @game, US,   "DuckAndCover"
      give_cards @game, USSR, "Fidel", "Comecon"

      assert_equal(
        ["USSR reveals their hand: Fidel, Comecon"],
        lines_from(@game) { @game.hint }
      )

      assert_instance_of Arbitrators::FreeMove, @game.hint
    end

    def test_us_gets_a_free_move_worth_one_op
      assert_move_accepted @game, US, free_move(:influence)
      assert_move_rejected @game, US, add_influence(US, "Canada", 2)
      assert_move_accepted @game, US, add_influence(US, "Canada", 1)

      assert_nil @game.hint
    end

    # It is "as if" the US played a card, so the same modifiers apply.
    def test_operations_are_modified
      put_in_effect @game, "Containment", by: US

      assert_move_accepted @game, US, free_move(:influence)
      assert_move_accepted @game, US, add_influence(US, "Canada", 2)

      assert_nil @game.hint
    end

    def test_us_can_decline_the_free_move
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint
    end

    # Unlike Aldrich Ames Remix. See Ruling #10.
    def test_ussr_hand_does_not_stay_revealed
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_empty @game.events_this_turn.modifiers(USSR, RevealedHand)
    end

    # The USSR is responsible for whatever happens in its own action round.
    def test_ussr_loses_if_the_us_causes_nuclear_war_in_its_action_round
      @game = Game.new
      @game.defcon.set(2)
      @game.countries.find("Cuba").add_influence(USSR, 1)

      start_action_round @game, USSR, holding: %w(CiaCreated)

      assert_move_accepted @game, USSR, play_card(USSR, "CiaCreated", EVENT)
      assert_move_accepted @game, US,   free_move(:coup)
      assert_move_accepted @game, US,   Instructions::Coup.new(
        player: US, country_name: "Cuba"
      )

      assert_nil @game.hint
      assert_equal US, @game.victory.winner
    end

    def free_move(operation)
      Instructions::FreeMove.new(player: US, operation: operation)
    end

  end
end
