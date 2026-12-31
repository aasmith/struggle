require "helper"

module CardEventTests
  class DeStalinizationTest < Struggle::Test

    def setup
      @game = game_with_event("DeStalinization")

      @game.countries.find("Poland").add_influence(USSR, 6)
    end

    def test_ussr_moves_four_influence
      assert_move_accepted @game, USSR, relocate("Poland", "Cuba", 2)
      assert_move_accepted @game, USSR, relocate("Poland", "Angola", 1)
      assert_move_rejected @game, USSR, relocate("Poland", "Chile", 2)
      assert_move_accepted @game, USSR, relocate("Poland", "Chile", 1)

      assert_influence @game, "Poland", ussr: 2
      assert_influence @game, "Cuba",   ussr: 2
      assert_influence @game, "Angola", ussr: 1
      assert_influence @game, "Chile",  ussr: 1

      assert_nil @game.hint, "Should only be able to move four"
    end

    def test_up_to_two_can_be_placed_in_a_country
      assert_move_rejected @game, USSR, relocate("Poland", "Cuba", 3)
      assert_move_accepted @game, USSR, relocate("Poland", "Cuba", 2)
      assert_move_rejected @game, USSR, relocate("Poland", "Cuba", 1)
    end

    def test_not_to_countries_that_the_us_controls
      take_control @game, US, "Cuba"
      @game.countries.find("Chile").add_influence(US, 1)

      assert_move_rejected @game, USSR, relocate("Poland", "Cuba", 1)
      assert_move_accepted @game, USSR, relocate("Poland", "Chile", 1)
    end

    def test_influence_has_to_be_there_to_be_moved
      @game.countries.find("Finland").add_influence(USSR, 1)

      assert_move_rejected @game, USSR, relocate("Finland", "Cuba", 2)
      assert_move_rejected @game, USSR, relocate("Hungary", "Cuba", 1)
    end

    def test_has_to_be_to_another_country
      assert_move_rejected @game, USSR, relocate("Poland", "Poland", 1)
    end

    def test_ussr_can_only_move_its_own_influence
      @game.countries.find("Poland").add_influence(US, 1)

      assert_move_rejected @game, USSR, Instructions::RelocateInfluence.new(
        influence: US, amount: 1, from: "Poland", to: "Cuba"
      )

      assert_move_rejected @game, USSR, add_influence(USSR, "Cuba", 1)
      assert_move_rejected @game, US,   relocate("Poland", "Cuba", 1)
    end

    def test_nothing_happens_when_there_is_no_influence_to_move
      game = game_with_event("DeStalinization")

      assert_nil game.hint
    end

    def test_ussr_can_stop_at_any_time
      assert_move_accepted @game, USSR, relocate("Poland", "Cuba", 1)
      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint
    end

    def relocate(from, to, amount)
      Instructions::RelocateInfluence.new(
        influence: USSR, amount: amount, from: from, to: to
      )
    end

  end
end
