require "helper"

module CardEventTests
  class BlockadeTest < Struggle::Test

    def setup
      @game = game_with_event("Blockade")

      @game.countries.find("West Germany").add_influence(US,   4)
      @game.countries.find("West Germany").add_influence(USSR, 1)
    end

    def test_us_can_discard_a_card_to_keep_its_influence
      give_cards @game, US, "DuckAndCover", "Nato"

      assert_move_accepted @game, US, discard(US, "DuckAndCover")

      assert_influence @game, "West Germany", us: 4, ussr: 1

      assert_equal %w(Nato),         @game.hand(US).map(&:ref)
      assert_equal %w(DuckAndCover), @game.discards.map(&:ref)

      assert_nil @game.hint, "Should only have to discard one card"
    end

    # Blockade asks for a card worth 3 ops or more, and NATO is worth 4.
    def test_card_can_be_worth_more_than_it_has_to_be
      give_cards @game, US, "Nato"

      assert_move_accepted @game, US, discard(US, "Nato")

      assert_influence @game, "West Germany", us: 4, ussr: 1
    end

    def test_card_has_to_be_discarded_and_not_played
      give_cards @game, US, "DuckAndCover"

      assert_move_rejected @game, US, play_card(US, "DuckAndCover", EVENT)
    end

    def test_us_loses_all_influence_in_west_germany_otherwise
      give_cards @game, US, "DuckAndCover"

      assert_move_accepted @game, US, Instructions::Noop.new

      assert_influence @game, "West Germany", us: 0, ussr: 1
      assert_equal %w(DuckAndCover), @game.hand(US).map(&:ref)

      assert_nil @game.hint
    end

    # The US can cancel the crisis while it is deciding, by removing 2 influence.
    def test_us_only_loses_what_is_left_after_cancelling_the_cuban_missile_crisis
      put_in_effect @game, "CubanMissileCrisis", by: USSR

      assert_move_accepted @game, US,
        Events::CardEvents::CubanMissileCrisis::RemoveMissiles.new(
          player: US, country_name: "West Germany"
        )

      assert_influence @game, "West Germany", us: 2, ussr: 1

      # Cancelling the crisis didn't answer Blockade, which is still waiting for the
      # US to discard a card. The US declines, so loses the rest of its influence.
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_influence @game, "West Germany", us: 0, ussr: 1
      assert_nil @game.hint
    end

    # Skipping the question would tell the USSR what the US isn't holding.
    def test_us_still_has_to_pass_without_a_suitable_card
      give_cards @game, US, "Fidel"

      assert_move_rejected @game, US, discard(US, "Fidel")
      assert_influence @game, "West Germany", us: 4, ussr: 1

      assert_move_accepted @game, US, Instructions::Noop.new
      assert_influence @game, "West Germany", us: 0, ussr: 1
    end

    def test_us_still_has_to_pass_with_an_empty_hand
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_influence @game, "West Germany", us: 0, ussr: 1
    end

    # Fidel is worth 2 ops. Scoring cards are never worth anything, even though
    # modified operations have a minimum of 1.
    def test_value_of_the_card_is_increased_by_events
      put_in_effect @game, "Containment", by: US
      give_cards @game, US, "Fidel", "CiaCreated", "AsiaScoring"

      assert_move_rejected @game, US, discard(US, "CiaCreated")
      assert_move_rejected @game, US, discard(US, "AsiaScoring")
      assert_move_accepted @game, US, discard(US, "Fidel")
    end

    # These are worth 3 and 4 ops.
    def test_value_of_the_card_is_decreased_by_events
      put_in_effect @game, "RedScarePurge", by: USSR
      give_cards @game, US, "DuckAndCover", "Nato"

      assert_move_rejected @game, US, discard(US, "DuckAndCover")
      assert_move_accepted @game, US, discard(US, "Nato")
    end

    # The China Card is worth 4 ops, but is never part of a hand.
    def test_card_has_to_be_in_the_us_hand
      @game.china_card.transfer_ready_for_play(US)
      give_cards @game, USSR, "Comecon"

      assert_move_rejected @game, US,   discard(US,   "TheChinaCard")
      assert_move_rejected @game, US,   discard(US,   "Comecon")
      assert_move_rejected @game, USSR, discard(USSR, "Comecon")
      assert_move_rejected @game, USSR, Instructions::Noop.new
    end

  end
end
