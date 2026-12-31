require "helper"

module CardEventTests
  class TerrorismTest < Struggle::Test

    def test_takes_one_card
      assert_equal 1, cards_taken_by(US,   from: 3)
      assert_equal 1, cards_taken_by(USSR, from: 3)
    end

    def test_only_ussr_takes_two_cards_after_iranian_hostage_crisis
      event = "IranianHostageCrisis"

      assert_equal 1, cards_taken_by(US,   from: 3, in_effect: event)
      assert_equal 2, cards_taken_by(USSR, from: 3, in_effect: event)
    end

    def test_takes_no_more_than_the_opponent_has
      assert_equal 0, cards_taken_by(US, from: 0)

      assert_equal 1,
        cards_taken_by(USSR, from: 1, in_effect: "IranianHostageCrisis")
    end

    # Plays Terrorism against an opponent with the given number of cards, and
    # returns how many of them were discarded.
    def cards_taken_by(player, from:, in_effect: nil)
      game = game_with_event("Terrorism")
      game.phasing_player.player = player
      game.events_in_effect.add(in_effect) if in_effect

      cards = game.cards.first(from)
      cards.each { |card| game.hands.add(player.opponent, card) }

      assert_nil game.hint

      taken = cards - game.hand(player.opponent)

      assert_equal ["Terrorism", *taken.map(&:ref)].sort,
        game.discards.map(&:ref).sort

      taken.size
    end

  end
end
