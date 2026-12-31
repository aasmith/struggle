require "helper"

module CardEventTests
  class SaltNegotiationsTest < Struggle::Test

    def setup
      # The USSR is the phasing player.
      @game = game_with_event("SaltNegotiations", die: OneSidedDie.new(1))
      @game.defcon.set(2)
    end

    def test_improves_defcon_by_two
      @game.hint

      assert_equal 4, @game.defcon.value
    end

    # With 4 ops in a country with a stability of 1, a coup would normally
    # remove 2 influence, plus the roll.
    def test_both_players_subtract_one_from_coups
      @game.hint

      assert_equal 2, influence_removed_by_coup(@game, US,   "Nicaragua")
      assert_equal 2, influence_removed_by_coup(@game, USSR, "Nigeria")
    end

    def test_player_can_take_a_card_from_the_discards
      discard "RedScarePurge", "Fidel"

      assert_move_accepted @game, USSR, reclaim(USSR, "RedScarePurge")

      assert_equal %w(RedScarePurge), @game.hand(USSR).map(&:ref)
      assert_equal %w(Fidel), @game.discards.map(&:ref)

      assert_nil @game.hint, "Should only be able to take one card"
    end

    def test_player_can_pass
      discard "Fidel"

      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_empty @game.hand(USSR)
      assert_nil @game.hint
    end

    def test_scoring_card_cannot_be_taken
      discard "AsiaScoring", "Fidel"

      assert_move_rejected @game, USSR, reclaim(USSR, "AsiaScoring")
    end

    def test_card_must_be_in_the_discards
      discard "Fidel"

      assert_move_rejected @game, USSR, reclaim(USSR, "DuckAndCover")
    end

    def test_card_cannot_be_played_straight_from_the_discards
      discard "Fidel"

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", EVENT)
    end

    def test_opponent_cannot_take_a_card
      discard "Fidel"

      assert_move_rejected @game, US, reclaim(US, "Fidel")
      assert_move_rejected @game, US, Instructions::Noop.new
    end

    def test_no_choice_when_there_is_nothing_to_take
      discard "AsiaScoring"

      assert_nil @game.hint
    end

    def discard(*card_refs)
      card_refs.each do |card_ref|
        @game.discards << @game.cards.find_by_ref(card_ref)
      end
    end

    def reclaim(player, card_ref)
      Instructions::ReclaimCard.new(player: player, card_ref: card_ref)
    end

  end
end
