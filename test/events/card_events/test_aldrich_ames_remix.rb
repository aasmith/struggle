require "helper"

module CardEventTests
  class AldrichAmesRemixTest < Struggle::Test

    def setup
      @game = game_with_event("AldrichAmesRemix")
    end

    # The USSR needs to know what it's choosing from.
    def test_us_hand_is_revealed_first
      give_cards @game, US,   "DuckAndCover"
      give_cards @game, USSR, "Fidel", "Comecon"

      assert_equal(
        "  US reveals their hand: Duck and Cover",
        lines_from(@game) { @game.hint }.first
      )
    end

    def test_ussr_discards_a_card_from_the_us_hand
      give_cards @game, US, "DuckAndCover", "Fidel"

      assert_move_accepted @game, USSR, discard(US, "DuckAndCover")

      assert_equal %w(Fidel),        @game.hand(US).map(&:ref)
      assert_equal %w(DuckAndCover), @game.discards.map(&:ref)

      assert_nil @game.hint, "Should only be able to discard one card"
    end

    def test_any_kind_of_card_can_be_discarded
      give_cards @game, US, "AsiaScoring"

      assert_move_accepted @game, USSR, discard(US, "AsiaScoring")
    end

    def test_ussr_has_to_choose_a_card_from_the_us_hand
      @game.china_card.transfer_ready_for_play(US)

      give_cards @game, US,   "Fidel"
      give_cards @game, USSR, "Comecon"

      assert_move_rejected @game, USSR, discard(US,   "Comecon")
      assert_move_rejected @game, USSR, discard(USSR, "Comecon")
      assert_move_rejected @game, USSR, discard(US,   "TheChinaCard")
      assert_move_rejected @game, USSR, Instructions::Noop.new
    end

    def test_us_does_not_get_to_choose
      give_cards @game, US, "Fidel", "DuckAndCover"

      assert_move_rejected @game, US, discard(US, "Fidel")
    end

    def test_nothing_to_choose_when_the_us_hand_is_empty
      assert_nil @game.hint
    end

    def test_us_hand_stays_revealed_for_the_rest_of_the_turn
      assert_nil @game.hint

      assert_hand_revealed US
      refute_hand_revealed USSR

      @game.engine.add_work_item Instructions::ClearEventsThisTurn.new
      assert_nil @game.hint

      refute_hand_revealed US
    end

    def assert_hand_revealed(player)
      refute_empty @game.events_this_turn.modifiers(player, RevealedHand)
    end

    def refute_hand_revealed(player)
      assert_empty @game.events_this_turn.modifiers(player, RevealedHand)
    end

  end
end
