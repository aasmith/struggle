require "helper"

module CardEventTests
  class NorthSeaOilTest < Struggle::Test

    def test_prevents_opec
      game = game_with_event("NorthSeaOil")

      assert_nil game.hint
      assert_event_prevented game, USSR, "Opec"
    end

    def test_us_gets_an_extra_action_round_for_one_turn_only
      @game = Game.new
      @game.turn.start

      start_turn_with_headlines ussr: "Nato", us: "NorthSeaOil"

      assert_move_accepted @game, US, Instructions::Noop.new
      assert_nil @game.hint, "The first turn should be over"

      start_turn_with_headlines ussr: "Nato", us: "Solidarity"

      assert_nil @game.hint, "Should not get another round in the next turn"
    end

    # There are no other action rounds.
    def start_turn_with_headlines(ussr:, us:)
      @game.engine.add_work_item(
        Instructions::Turn.new(num_cards: 0, num_rounds: 0)
      )

      choose_headline @game, USSR, ussr
      choose_headline @game, US,   us
    end

  end
end
