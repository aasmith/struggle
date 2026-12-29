require "helper"

# See the assumptions about We Will Bury You in RULINGS.md.

module CardEventTests
  class WeWillBuryYouTest < Struggle::Test

    def setup
      @game = Game.new
      put_in_effect @game, "WeWillBuryYou", by: USSR
    end

    def test_only_degrades_defcon_to_begin_with
      assert_equal 4, @game.defcon.value
      assert_equal 0, @game.victory_track.score
    end

    # An Evil Empire is worth 1 VP to the US, who would otherwise reach 20 VP.
    def test_ussr_gains_three_vp_before_the_us_gains_any
      @game.victory_track.award(US, 19)

      play_action_round US, "AnEvilEmpire", EVENT

      assert_equal 17, @game.victory_track.score
      assert_nil @game.victory.winner
    end

    def test_ussr_gains_three_vp_if_the_us_passes
      pass US

      assert_equal(-3, @game.victory_track.score)
    end

    def test_only_affects_the_next_round
      2.times { pass US }

      assert_equal(-3, @game.victory_track.score)
    end

    def test_un_intervention_stops_it
      play_un_intervention US
      pass US

      assert_equal 0, @game.victory_track.score
    end

    def test_un_intervention_does_not_stop_it_when_played_for_operations
      play_action_round US, "UnIntervention", INFLUENCE

      assert_equal(-3, @game.victory_track.score)
    end

    def test_ussr_rounds_make_no_difference
      play_un_intervention USSR

      assert_equal 0, @game.victory_track.score

      pass US

      assert_equal(-3, @game.victory_track.score)
    end

    # When the US plays the card, it's the round after this one that matters.
    def test_starts_in_the_next_round_when_the_us_plays_the_card
      [[EVENT, INFLUENCE], [INFLUENCE, EVENT]].each do |card_actions|
        @game = Game.new

        play_action_round US, "WeWillBuryYou", *card_actions
        assert_equal 0, @game.victory_track.score

        pass US
        assert_equal(-3, @game.victory_track.score)
      end
    end

    # Neither headline does anything without other events being in effect.
    def test_waits_for_an_action_round_in_the_next_turn
      @game.engine.add_work_item(
        Instructions::ClearEventsThisTurn.new,
        Instructions::HeadlinePhase.new
      )

      choose_headline @game, USSR, "Nato"
      choose_headline @game, US,   "Solidarity"

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score

      pass US

      assert_equal(-3, @game.victory_track.score)
    end

    # North Sea Oil gives the US the extra round.
    def test_an_extra_action_round_counts_as_the_next_round
      put_in_effect @game, "NorthSeaOil", by: US

      @game.engine.add_work_item(
        Instructions::OptionalActionRound.new(player: US)
      )

      assert_move_accepted @game, US, Instructions::Noop.new

      assert_equal(-3, @game.victory_track.score)
    end

    # Only The China Card is worth anything on an empty board.
    def test_never_awarded_if_the_game_ends_first
      @game.engine.add_work_item Instructions::FinalScoring.new

      assert_nil @game.hint
      assert_equal(-1, @game.victory_track.score)
    end

    # A single point is enough to use the card for operations.
    def play_action_round(player, card_ref, *card_actions)
      start_action_round @game, player, holding: [card_ref]

      card_actions.each do |card_action|
        assert_move_accepted @game, player,
          play_card(player, card_ref, card_action)

        place_influence player if card_action == INFLUENCE
      end

      assert_nil @game.hint, "The action round should be over"
    end

    def play_un_intervention(player)
      opponent_card = player.us? ? "KoreanWar" : "TrumanDoctrine"

      start_action_round @game, player,
        holding: ["UnIntervention", opponent_card]

      assert_move_accepted @game, player,
        play_card(player, "UnIntervention", EVENT)

      assert_move_accepted @game, player,
        play_card(player, opponent_card, INFLUENCE)

      place_influence player

      assert_nil @game.hint, "The action round should be over"
    end

    def place_influence(player)
      assert_move_accepted @game, player,
        add_influence(player, player.us? ? "Canada" : "Finland")

      return unless @game.hint.is_a?(Arbitrators::AddRestrictedInfluence)

      assert_move_accepted @game, player, Instructions::Noop.new
    end

    # Only possible with an empty hand.
    def pass(player)
      start_action_round @game, player

      assert_move_accepted @game, player, Instructions::Noop.new
      assert_nil @game.hint, "The action round should be over"
    end

  end
end
