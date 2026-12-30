require "helper"

module CardEventTests
  class AbmTreatyTest < Struggle::Test

    def setup
      @game = game_with_event("AbmTreaty")
      @game.defcon.set(3)
    end

    def test_improves_defcon
      @game.hint

      assert_equal 4, @game.defcon.value
    end

    def test_gives_a_free_move_worth_four_ops
      assert_move_accepted @game, USSR, Instructions::FreeMove.new(
        player: USSR, operation: :influence
      )

      assert_move_rejected @game, USSR, add_influence(USSR, "Poland", 5)
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 4)

      assert_nil @game.hint
    end

    # These are operations, unlike the free coup from an event such as Junta.
    def test_coup_counts_towards_military_ops
      @game.countries.find("Panama").add_influence(US, 1)

      assert_move_accepted @game, USSR, Instructions::FreeMove.new(
        player: USSR, operation: :coup
      )

      assert_move_accepted @game, USSR, Instructions::Coup.new(
        player: USSR, country_name: "Panama"
      )

      assert_equal 4, @game.military_ops.value(USSR)
    end

    def test_can_decline_free_move
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint
    end

  end
end
