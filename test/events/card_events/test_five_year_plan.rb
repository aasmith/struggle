require "helper"

module CardEventTests
  class FiveYearPlanTest < Struggle::Test

    def setup
      @game = Game.new
    end

    def test_us_card_is_played_for_the_event
      play_with_hand "PanamaCanalReturned"

      assert_equal 1, @game.countries.find("Panama").influence(US)

      assert_empty @game.hand(USSR)
      assert_includes @game.removed, card("PanamaCanalReturned")
    end

    def test_us_card_is_discarded_when_its_event_is_prevented
      play_with_hand "Nato"

      refute_includes @game.events_in_effect, "Nato"

      assert_empty @game.hand(USSR)
      assert_includes @game.discards, card("Nato")
    end

    def test_ussr_card_is_discarded_without_the_event
      play_with_hand "Nasser"

      assert_equal 0, @game.countries.find("Egypt").influence(USSR)

      assert_empty @game.hand(USSR)
      assert_includes @game.discards, card("Nasser")
    end

    def test_neutral_card_is_discarded_without_the_event
      play_with_hand "NuclearTestBan"

      assert_equal 0, @game.victory_track.score

      assert_empty @game.hand(USSR)
      assert_includes @game.discards, card("NuclearTestBan")
    end

    def test_only_one_card_is_taken
      play_with_hand "Nasser", "NuclearTestBan", "Nato"

      assert_equal 2, @game.hand(USSR).size
    end

    def test_nothing_is_taken_from_an_empty_hand
      play_with_hand

      assert_equal [card("FiveYearPlan")], @game.discards.to_a
    end

    def play_with_hand(*card_refs)
      card_refs.each { |ref| @game.hands.add(USSR, card(ref)) }

      @game.engine.add_work_item Events::CardEvents::FiveYearPlan.new

      assert_nil @game.hint
    end

    def card(card_ref)
      @game.cards.find_by_ref(card_ref)
    end

  end
end
