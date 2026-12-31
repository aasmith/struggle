require "helper"

module CardEventTests
  class AskNotWhatYourCountryTest < Struggle::Test

    def setup
      @game = game_with_event("AskNotWhatYourCountry")

      give_cards @game, US,   "Fidel", "AsiaScoring", "Nato"
      give_cards @game, USSR, "Comecon"

      add_to_deck "Blockade", "Nasser", "DuckAndCover", "Containment"
    end

    def test_us_replaces_the_cards_it_discards
      assert_move_accepted @game, US, discard(US, "Fidel")
      assert_move_accepted @game, US, discard(US, "AsiaScoring")
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint

      assert_equal 3, @game.hand(US).size
      assert_equal 2, @game.deck.size

      assert_includes @game.hand(US).map(&:ref), "Nato"
      assert_equal %w(AsiaScoring Fidel), @game.discards.map(&:ref).sort

      assert_equal %w(Comecon), @game.hand(USSR).map(&:ref)
    end

    # The US has to decide how many cards to discard before seeing any new ones.
    def test_nothing_is_drawn_until_the_us_has_finished_discarding
      assert_move_accepted @game, US, discard(US, "Fidel")

      assert_equal %w(AsiaScoring Nato), @game.hand(US).map(&:ref)
      assert_equal 4, @game.deck.size
    end

    def test_entire_hand_can_be_replaced
      %w(Fidel AsiaScoring Nato).each do |card_ref|
        assert_move_accepted @game, US, discard(US, card_ref)
      end

      assert_nil @game.hint, "There is nothing left to discard"

      assert_equal 3, @game.hand(US).size
      assert_equal %w(AsiaScoring Fidel Nato), @game.discards.map(&:ref).sort
    end

    def test_us_can_keep_every_card
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint

      assert_equal %w(Fidel AsiaScoring Nato), @game.hand(US).map(&:ref)
      assert_equal 4, @game.deck.size
    end

    # Including the ones that were only just discarded.
    def test_discards_are_shuffled_when_the_deck_runs_out
      3.times { @game.deck.draw }

      assert_move_accepted @game, US, discard(US, "Fidel")
      assert_move_accepted @game, US, discard(US, "AsiaScoring")
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint

      assert_equal 3, @game.hand(US).size
      assert_equal 1, @game.deck.size
      assert_empty @game.discards
    end

    def test_cards_cannot_be_played_instead
      assert_move_rejected @game, US, play_card(US, "Nato", INFLUENCE)
    end

    def test_only_the_us_can_discard
      assert_move_rejected @game, USSR, discard(USSR, "Comecon")
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_rejected @game, US,   discard(US, "Comecon")
    end

    def add_to_deck(*card_refs)
      @game.deck.add(card_refs.map { |ref| @game.cards.find_by_ref(ref) })
    end

  end
end
