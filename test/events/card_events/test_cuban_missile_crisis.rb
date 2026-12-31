require "helper"

# See the assumptions about Cuban Missile Crisis in RULINGS.md.

module CardEventTests
  class CubanMissileCrisisTest < Struggle::Test

    def setup
      @game = Game.new(die: OneSidedDie.new(1))
    end

    def test_sets_defcon_to_two
      play_crisis US

      assert_equal 2, @game.defcon.value
      assert_nil @game.victory.winner
    end

    ## Coups

    def test_opponent_loses_by_attempting_a_coup_anywhere
      [[US, USSR], [USSR, US]].each do |player, opponent|
        @game = Game.new(die: OneSidedDie.new(1))
        play_crisis player

        attempt_coup opponent, "Haiti"

        assert_nil @game.hint
        assert_equal player, @game.victory.winner

        assert_equal(
          "Coup attempted by #{opponent} during Cuban Missile Crisis",
          @game.victory.reason
        )
      end
    end

    # It comes before anything else, so there is no roll.
    def test_opponent_loses_before_the_coup_happens
      @game = Game.new(die: ProgrammedDie.new)
      play_crisis US

      attempt_coup USSR, "Haiti"

      assert_equal US, @game.victory.winner
      assert_equal 0,  @game.military_ops.value(USSR)
    end

    def test_player_can_still_attempt_a_coup
      play_crisis US

      attempt_coup US, "Haiti"

      assert_nil @game.victory.winner
    end

    # Lone Gunman would otherwise lose the game for the US, as the phasing player.
    def test_opponent_loses_in_the_players_own_action_round
      play_crisis US
      @game.countries.find("Panama").add_influence(US, 1)

      start_action_round @game, US, holding: %w(LoneGunman)

      assert_move_accepted @game, US, play_card(US, "LoneGunman", EVENT)
      assert_move_accepted @game, USSR, Instructions::FreeMove.new(
        player: USSR, operation: :coup
      )
      assert_move_accepted @game, USSR, coup(USSR, "Panama")

      assert_nil @game.hint
      assert_equal US, @game.victory.winner
    end

    # The card says "Does not affect Cuban Missile Crisis".
    def test_nuclear_subs_does_not_protect_the_us
      put_in_effect @game, "NuclearSubs", by: US
      play_crisis USSR

      attempt_coup US, "Panama"

      assert_equal USSR, @game.victory.winner
    end

    def test_applies_to_free_coups
      play_crisis US
      @game.countries.find("Haiti").add_influence(US, 1)

      start_action_round @game, USSR, holding: %w(Junta)

      assert_move_accepted @game, USSR, play_card(USSR, "Junta", EVENT)
      assert_move_accepted @game, USSR, add_influence(USSR, "Cuba", 2)
      assert_move_accepted @game, USSR, coup(USSR, "Haiti")

      assert_equal US, @game.victory.winner
    end

    def test_ends_with_the_turn
      play_crisis US

      @game.engine.add_work_item Instructions::ClearEventsThisTurn.new
      assert_nil @game.hint

      attempt_coup USSR, "Haiti"

      assert_nil @game.victory.winner
    end

    ## Cancelling

    def test_ussr_can_cancel_it_by_removing_influence_from_cuba
      play_crisis US
      @game.countries.find("Cuba").add_influence(USSR, 3)

      start_action_round @game, USSR, holding: %w(Comecon)
      waiting_for = @game.hint

      assert_move_accepted @game, USSR, remove_missiles(USSR, "Cuba")

      assert_influence @game, "Cuba", ussr: 1
      assert_same waiting_for, @game.hint, "The USSR should still have to play"

      attempt_coup USSR, "Haiti"

      assert_nil @game.victory.winner
    end

    def test_us_can_cancel_it_by_removing_influence_from_west_germany_or_turkey
      ["West Germany", "Turkey"].each do |country_name|
        @game = Game.new(die: OneSidedDie.new(1))
        play_crisis USSR

        @game.countries.find(country_name).add_influence(US, 2)
        start_action_round @game, US, holding: %w(DuckAndCover)

        assert_move_accepted @game, US, remove_missiles(US, country_name)
        assert_influence @game, country_name

        attempt_coup US, "Haiti"

        assert_nil @game.victory.winner
      end
    end

    # It isn't too late until the country has been chosen.
    def test_can_be_cancelled_after_choosing_to_coup
      play_crisis US

      @game.countries.find("Cuba").add_influence(USSR, 2)
      @game.countries.find("Haiti").add_influence(US, 1)

      start_action_round @game, USSR, holding: %w(Comecon)

      assert_move_accepted @game, USSR, play_card(USSR, "Comecon", COUP)
      assert_move_accepted @game, USSR, remove_missiles(USSR, "Cuba")
      assert_move_accepted @game, USSR, coup(USSR, "Haiti")

      assert_nil @game.hint
      assert_nil @game.victory.winner
    end

    def test_influence_has_to_come_from_a_single_country
      play_crisis USSR

      @game.countries.find("West Germany").add_influence(US, 1)
      @game.countries.find("Turkey").add_influence(US, 1)

      start_action_round @game, US, holding: %w(DuckAndCover)

      assert_move_rejected @game, US, remove_missiles(US, "West Germany")
      assert_move_rejected @game, US, remove_missiles(US, "Turkey")
    end

    def test_only_works_in_the_countries_on_the_card
      play_crisis US

      ["Cuba", "Turkey", "Poland"].each do |country_name|
        @game.countries.find(country_name).add_influence(USSR, 2)
        @game.countries.find(country_name).add_influence(US,   2)
      end

      start_action_round @game, USSR, holding: %w(Comecon)

      ["Poland", "Turkey", "cuba", "Nowhere", nil].each do |country_name|
        assert_move_rejected @game, USSR, remove_missiles(USSR, country_name)
      end

      assert_move_accepted @game, USSR, remove_missiles(USSR, "Cuba")
      assert_influence @game, "Cuba", us: 2
    end

    # Such as in the middle of a move by their opponent.
    def test_cannot_be_cancelled_while_waiting_for_the_other_player
      play_crisis US
      @game.countries.find("Cuba").add_influence(USSR, 2)

      start_action_round @game, US, holding: %w(DuckAndCover)

      assert_move_rejected @game, USSR, remove_missiles(USSR, "Cuba")
      assert_move_rejected @game, US,   remove_missiles(USSR, "Cuba")
      assert_influence @game, "Cuba", ussr: 2
    end

    def test_only_the_affected_player_can_cancel_it
      play_crisis USSR
      @game.countries.find("Cuba").add_influence(USSR, 2)

      start_action_round @game, USSR, holding: %w(Comecon)

      assert_move_rejected @game, USSR, remove_missiles(USSR, "Cuba")
    end

    def test_influence_cannot_be_removed_without_a_crisis
      @game.countries.find("Cuba").add_influence(USSR, 4)
      start_action_round @game, USSR, holding: %w(Comecon)

      assert_move_rejected @game, USSR, remove_missiles(USSR, "Cuba")

      play_crisis US

      assert_move_accepted @game, USSR, remove_missiles(USSR, "Cuba")
      assert_move_rejected @game, USSR, remove_missiles(USSR, "Cuba")
      assert_influence @game, "Cuba", ussr: 2
    end

    # It has to be the player's own choice.
    def test_not_cancelled_when_an_event_removes_the_influence
      play_crisis US
      @game.countries.find("Cuba").add_influence(USSR, 2)

      @game.engine.add_work_item remove_influence(USSR, "Cuba", 2)
      assert_nil @game.hint

      attempt_coup USSR, "Haiti"

      assert_equal US, @game.victory.winner
    end

    # The US has 3 ops left. Without any influence, West Germany is controlled by
    # the USSR, so the first influence costs 2 and the second costs 1.
    def test_removing_influence_can_change_the_cost_of_placing_it
      play_crisis USSR

      @game.countries.find("West Germany").add_influence(US,   2)
      @game.countries.find("West Germany").add_influence(USSR, 4)

      start_action_round @game, US, holding: %w(NuclearTestBan)

      assert_move_accepted @game, US, play_card(US, "NuclearTestBan", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada")
      assert_move_accepted @game, US, remove_missiles(US, "West Germany")
      assert_move_accepted @game, US, add_influence(US, "West Germany", 2)

      assert_nil @game.hint, "Should have used all of the points"
      assert_influence @game, "West Germany", us: 2, ussr: 4
    end

    def play_crisis(player)
      put_in_effect @game, "CubanMissileCrisis", by: player
    end

    # The opponent has enough influence for a coup to be possible.
    def attempt_coup(player, country_name)
      @game.countries.find(country_name).add_influence(player.opponent, 1)

      @game.engine.add_work_item Arbitrators::Coup.new(
        player: player, ops_counter: OpsCounter.new(1)
      )

      assert_move_accepted @game, player, coup(player, country_name)
    end

    def coup(player, country_name)
      Instructions::Coup.new(player: player, country_name: country_name)
    end

    def remove_missiles(player, country_name)
      Events::CardEvents::CubanMissileCrisis::RemoveMissiles.new(
        player: player, country_name: country_name
      )
    end

  end
end
