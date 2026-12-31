require "helper"

module CardEventTests
  class ChernobylTest < Struggle::Test

    def setup
      @game = game_with_event("Chernobyl")

      %w(Poland Iran).each do |name|
        @game.countries.find(name).add_influence(USSR, 1)
        @game.countries.find(name).add_influence(US, 1)
      end
    end

    def test_us_has_to_choose_a_region
      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_rejected @game, USSR, choose(Europe)

      # Southeast Asia is a part of Asia.
      assert_move_rejected @game, US, choose(SoutheastAsia)
      assert_move_rejected @game, US, choose("Narnia")

      assert_move_accepted @game, US, choose(Europe)
      assert_nil @game.hint

      assert_equal %w(Chernobyl), @game.events_this_turn.affecting(USSR)
    end

    def test_ussr_cannot_place_influence_there_using_operations
      assert_move_accepted @game, US, choose(Europe)

      use_operations USSR
      assert_move_rejected @game, USSR, add_influence(USSR, "Poland")
      assert_move_accepted @game, USSR, add_influence(USSR, "Iran")
    end

    def test_us_is_not_restricted
      assert_move_accepted @game, US, choose(Europe)

      use_operations US
      assert_move_accepted @game, US, add_influence(US, "Poland")
    end

    def test_events_can_still_add_influence
      assert_move_accepted @game, US, choose(Europe)

      @game.engine.add_work_item @game.events.find("Comecon")
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland")
    end

    def test_ends_with_the_turn
      assert_move_accepted @game, US, choose(Europe)
      @game.engine.add_work_item Instructions::ClearEventsThisTurn.new
      @game.hint

      use_operations USSR
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland")
    end

    def choose(region_name)
      Events::CardEvents::Chernobyl::DesignateRegion.new(
        region_name: region_name
      )
    end

    def use_operations(player)
      @game.engine.add_work_item Arbitrators::AddRestrictedInfluence.new(
        player: player, influence: player, ops_counter: OpsCounter.new(3)
      )
    end

  end
end
