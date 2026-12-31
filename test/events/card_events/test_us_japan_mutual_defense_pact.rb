require "helper"

module CardEventTests
  class UsJapanMutualDefensePactTest < Struggle::Test

    def setup
      @game = game_with_event("UsJapanMutualDefensePact")
      @japan = @game.countries.find("Japan")
    end

    # Japan has a stability of 4.
    def test_us_gets_enough_influence_for_control
      @japan.add_influence(US, 1)
      @japan.add_influence(USSR, 2)

      assert_nil @game.hint

      assert_influence @game, "Japan", us: 6, ussr: 2
    end

    def test_us_only_needs_one_more_for_control
      @japan.add_influence(US, 3)

      assert_nil @game.hint

      assert_influence @game, "Japan", us: 4
    end

    def test_nothing_is_added_when_the_us_already_has_control
      @japan.add_influence(US, 5)

      assert_nil @game.hint

      assert_influence @game, "Japan", us: 5
    end

    def test_ussr_cannot_coup_or_realign_in_japan
      assert_nil @game.hint
      @game.countries.find("South Korea").add_influence(US, 1)

      wait_for Arbitrators::Coup, USSR
      assert_move_rejected @game, USSR, coup(USSR, "Japan")
      assert_move_accepted @game, USSR, coup(USSR, "South Korea")

      @game.countries.find("South Korea").add_influence(US, 1)

      wait_for Arbitrators::Realignment, USSR
      assert_move_rejected @game, USSR, realign(USSR, "Japan")
      assert_move_accepted @game, USSR, realign(USSR, "South Korea")
    end

    def test_us_is_not_restricted
      assert_nil @game.hint
      @japan.add_influence(USSR, 1)

      wait_for Arbitrators::Coup, US
      assert_move_accepted @game, US, coup(US, "Japan")
    end

    def wait_for(arbitrator, player)
      @game.engine.add_work_item arbitrator.new(
        player: player, ops_counter: OpsCounter.new(4)
      )
    end

    def coup(player, country_name)
      Instructions::Coup.new(player: player, country_name: country_name)
    end

    def realign(player, country_name)
      Instructions::Realignment.new(player: player, country_name: country_name)
    end

  end
end
