require "helper"

module CardEventTests
  class LatinAmericanDeathSquadsTest < Struggle::Test

    # Every country used here has a stability of 1, so a coup with 4 ops removes
    # 2 influence, plus the roll.

    def setup
      @game = Game.new(die: OneSidedDie.new(1))
    end

    def test_player_adds_one_to_coups
      play_event USSR

      assert_equal 4, coup(USSR, "Nicaragua")
      assert_equal 4, coup(USSR, "Colombia")
    end

    def test_opponent_subtracts_one_from_coups
      play_event USSR

      assert_equal 2, coup(US, "Nicaragua")
      assert_equal 2, coup(US, "Colombia")
    end

    def test_no_effect_outside_of_central_and_south_america
      play_event USSR

      assert_equal 3, coup(USSR, "Nigeria")
      assert_equal 3, coup(US,   "Sudan")
    end

    # See Ruling #4.
    def test_military_ops_are_not_affected
      play_event USSR

      coup USSR, "Nicaragua"
      coup US,   "Colombia"

      assert_equal 4, @game.military_ops.value(USSR)
      assert_equal 4, @game.military_ops.value(US)
    end

    # The US roll becomes -1. There is no minimum, see Ruling #4a.
    def test_effect_accumulates
      play_event USSR
      play_event USSR

      assert_equal 5, coup(USSR, "Nicaragua")
      assert_equal 1, coup(US,   "Colombia")
    end

    def test_no_effect_when_both_players_play_it
      play_event USSR
      play_event US

      assert_equal 3, coup(USSR, "Nicaragua")
      assert_equal 3, coup(US,   "Colombia")
    end

    def play_event(player)
      @game.phasing_player.player = player
      @game.engine.add_work_item(
        Events::CardEvents::LatinAmericanDeathSquads.new
      )

      assert_nil @game.hint
    end

    def coup(player, country_name)
      influence_removed_by_coup(@game, player, country_name)
    end

  end
end
