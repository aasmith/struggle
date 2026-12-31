require "helper"

module CardEventTests
  class TheReformerTest < Struggle::Test

    def setup
      @game = game_with_event("TheReformer")
    end

    def test_ussr_adds_four_influence_with_up_to_two_per_country
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 2)
      assert_move_rejected @game, USSR, add_influence(USSR, "Poland", 1)
      assert_move_accepted @game, USSR, add_influence(USSR, "France", 2)

      assert_nil @game.hint
    end

    def test_ussr_adds_six_influence_when_ahead
      @game.victory_track.award(USSR, 1)

      %w(Poland France Italy).each do |name|
        assert_move_accepted @game, USSR, add_influence(USSR, name, 2)
      end

      assert_nil @game.hint
    end

    def test_ussr_only_adds_four_influence_when_the_us_is_ahead
      @game.victory_track.award(US, 1)

      add_all_influence
    end

    def test_influence_can_only_be_added_in_europe
      assert_move_rejected @game, USSR, add_influence(USSR, "Iran", 1)
    end

    def test_ussr_cannot_coup_in_europe
      add_all_influence
      add_us_influence "Italy", "Iran"

      wait_for Arbitrators::Coup, USSR
      assert_move_rejected @game, USSR, coup(USSR, "Italy")
      assert_move_accepted @game, USSR, coup(USSR, "Iran")
    end

    def test_ussr_can_still_realign_in_europe
      add_all_influence
      add_us_influence "Italy"

      wait_for Arbitrators::Realignment, USSR

      assert_move_accepted @game, USSR, Instructions::Realignment.new(
        player: USSR, country_name: "Italy"
      )
    end

    # The only US influence is in Europe, so there is nowhere for a coup. The rolls are
    # always the same, so the realignment doesn't remove it.
    def test_ussr_cannot_play_a_card_for_a_coup_with_nowhere_to_use_it
      @game = game_with_event("TheReformer", die: OneSidedDie.new(3))

      add_all_influence
      add_us_influence "Italy"

      start_action_round @game, USSR, holding: %w(Comecon)

      assert_move_rejected @game, USSR, play_card(USSR, "Comecon", COUP)
      assert_move_accepted @game, USSR, play_card(USSR, "Comecon", REALIGNMENT)
      assert_move_accepted @game, USSR, realign("Italy")

      assert @game.hint, "Italy can still be realigned"
    end

    def realign(country_name)
      Instructions::Realignment.new(player: USSR, country_name: country_name)
    end

    def test_us_is_not_restricted
      add_all_influence

      wait_for Arbitrators::Coup, US
      assert_move_accepted @game, US, coup(US, "Poland")
    end

    # Glasnost gives the USSR a free move.
    def test_is_in_effect
      add_all_influence

      assert_includes @game.events_in_effect, "TheReformer"
    end

    def add_all_influence
      %w(Poland Hungary).each do |name|
        assert_move_accepted @game, USSR, add_influence(USSR, name, 2)
      end

      assert_nil @game.hint
    end

    def add_us_influence(*country_names)
      country_names.each do |name|
        @game.countries.find(name).add_influence(US, 1)
      end
    end

    def wait_for(arbitrator, player)
      @game.engine.add_work_item arbitrator.new(
        player: player, ops_counter: OpsCounter.new(4)
      )
    end

    def coup(player, country_name)
      Instructions::Coup.new(player: player, country_name: country_name)
    end

  end
end
