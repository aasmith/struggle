require "helper"

# See the assumptions about U2 Incident in RULINGS.md.

module CardEventTests
  class U2IncidentTest < Struggle::Test

    def setup
      @game = Game.new
    end

    def test_ussr_gains_one_vp
      put_in_effect @game, "U2Incident", by: USSR

      assert_equal(-1, @game.victory_track.score)
    end

    def test_ussr_gains_another_vp_if_either_player_plays_un_intervention
      [US, USSR].each do |player|
        @game = Game.new
        put_in_effect @game, "U2Incident", by: USSR

        play_un_intervention player

        assert_equal(-2, @game.victory_track.score)
      end
    end

    def test_un_intervention_counts_when_chosen_by_star_wars
      put_in_effect @game, "U2Incident", by: USSR

      @game.space_race.advance(US)
      @game.discards << @game.cards.find_by_ref("UnIntervention")

      start_action_round @game, US, holding: %w(StarWars Comecon)

      assert_move_accepted @game, US, play_card(US, "StarWars", EVENT)
      assert_move_accepted @game, US, play_card(US, "UnIntervention", EVENT)

      assert_equal(-2, @game.victory_track.score)
    end

    def test_un_intervention_has_to_be_played_for_the_event
      put_in_effect @game, "U2Incident", by: USSR

      start_action_round @game, US, holding: %w(UnIntervention)

      assert_move_accepted @game, US, play_card(US, "UnIntervention", INFLUENCE)

      assert_equal(-1, @game.victory_track.score)
    end

    def test_no_additional_vp_for_other_events
      put_in_effect @game, "U2Incident", by: USSR

      start_action_round @game, US, holding: %w(PanamaCanalReturned)

      assert_move_accepted @game, US,
        play_card(US, "PanamaCanalReturned", EVENT)

      assert_equal(-1, @game.victory_track.score)
    end

    def test_un_intervention_has_to_be_played_later
      play_un_intervention US
      put_in_effect @game, "U2Incident", by: USSR

      assert_equal(-1, @game.victory_track.score)
    end

    def test_un_intervention_has_to_be_played_this_turn
      put_in_effect @game, "U2Incident", by: USSR

      @game.engine.add_work_item Instructions::ClearEventsThisTurn.new
      assert_nil @game.hint

      play_un_intervention US

      assert_equal(-1, @game.victory_track.score)
    end

    def test_additional_vp_is_only_awarded_once
      put_in_effect @game, "U2Incident", by: USSR

      play_un_intervention US
      play_un_intervention USSR

      assert_equal(-2, @game.victory_track.score)
    end

    def test_un_intervention_can_cancel_it
      play_un_intervention US, with: "U2Incident"

      assert_equal 0, @game.victory_track.score
    end

    # Plays an entire action round, without using the opponent's operations.
    def play_un_intervention(player, with: nil)
      with ||= player.us? ? "Comecon" : "DuckAndCover"

      start_action_round @game, player, holding: ["UnIntervention", with]

      assert_move_accepted @game, player,
        play_card(player, "UnIntervention", EVENT)

      assert_move_accepted @game, player, Instructions::DiscardFromHand.new(
        player: player, card_ref: with
      )

      assert_nil @game.hint, "The action round should be over"
    end

  end
end
