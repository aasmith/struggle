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

    # A trapped round is still an action round.
    def test_ussr_gains_three_vp_if_the_us_is_trapped_by_quagmire
      put_in_effect @game, "Quagmire", by: USSR
      start_action_round @game, US, holding: %w(DuckAndCover UnIntervention)

      assert_move_rejected @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, discard(US, "DuckAndCover")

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

    # Star Wars could bring up UN Intervention, so the USSR has to wait and see.

    def test_un_intervention_stops_it_when_chosen_by_star_wars
      play_star_wars discards: %w(UnIntervention), holding: %w(KoreanWar)

      assert_equal 0, @game.victory_track.score

      assert_move_accepted @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, discard(US, "KoreanWar")

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score

      pass US
      assert_equal 0, @game.victory_track.score, "Should be over"
    end

    # The US would otherwise reach 20 VP first.
    def test_ussr_gains_three_vp_before_another_event_chosen_by_star_wars
      @game.victory_track.award(US, 19)

      play_star_wars discards: %w(UnIntervention AnEvilEmpire),
                      holding: %w(KoreanWar)

      assert_move_accepted @game, US, play_card(US, "AnEvilEmpire", EVENT)

      assert_nil @game.hint
      assert_equal 17, @game.victory_track.score
      assert_nil @game.victory.winner
    end

    def test_ussr_gains_three_vp_after_the_round_if_star_wars_does_nothing
      play_star_wars discards: [], holding: []

      assert_nil @game.hint
      assert_equal(-3, @game.victory_track.score)
    end

    def test_un_intervention_stops_it_when_drawn_by_grain_sales
      give_cards @game, USSR, "UnIntervention"
      start_action_round @game, US, holding: %w(GrainSalesToSoviets KoreanWar)

      assert_move_accepted @game, US,
        play_card(US, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, discard(US, "KoreanWar")

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score
    end

    def test_un_intervention_stops_it_when_used_with_a_card_drawn_by_grain_sales
      give_cards @game, USSR, "KoreanWar"
      start_action_round @game, US,
        holding: %w(GrainSalesToSoviets UnIntervention)

      assert_move_accepted @game, US,
        play_card(US, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, discard(US, "KoreanWar")

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score
    end

    def test_un_intervention_stops_it_when_it_comes_from_missile_envy
      give_cards @game, USSR, "UnIntervention"
      start_action_round @game, US, holding: %w(MissileEnvy KoreanWar)

      assert_move_accepted @game, US, play_card(US, "MissileEnvy", EVENT)
      assert_move_accepted @game, US, discard(US, "KoreanWar")

      assert_nil @game.hint
      assert_equal 0, @game.victory_track.score
    end

    # Nothing goes with UN Intervention, so its event doesn't happen.
    def test_un_intervention_does_not_stop_it_without_a_ussr_card
      give_cards @game, USSR, "UnIntervention"
      start_action_round @game, US, holding: %w(MissileEnvy)

      assert_move_accepted @game, US, play_card(US, "MissileEnvy", EVENT)

      assert_nil @game.hint
      assert_equal(-3, @game.victory_track.score)
    end

    def test_ussr_gains_three_vp_after_the_round_if_the_us_returns_the_card
      give_cards @game, USSR, "UnIntervention"
      start_action_round @game, US, holding: %w(GrainSalesToSoviets)

      assert_move_accepted @game, US,
        play_card(US, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US, Instructions::Noop.new
      assert_equal 0, @game.victory_track.score

      # Doesn't use the operations either.
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint
      assert_equal(-3, @game.victory_track.score)
    end

    # Five Year Plan could bring up Star Wars.
    def test_ussr_gains_three_vp_before_an_event_drawn_by_five_year_plan
      @game.victory_track.award(US, 19)
      give_cards @game, USSR, "AnEvilEmpire"

      play_action_round US, "FiveYearPlan", EVENT

      assert_equal 17, @game.victory_track.score
      assert_nil @game.victory.winner
    end

    # The game ends in the middle of the round, so the USSR can't be left waiting.
    # The US gives it another 6 VP.
    def test_ussr_gains_three_vp_before_wargames_ends_the_game
      @game.victory_track.award(US, 8)
      @game.defcon.set(2)

      start_action_round @game, US, holding: %w(Wargames)

      assert_move_accepted @game, US, play_card(US, "Wargames", EVENT)
      assert_move_accepted @game, US,
        Events::CardEvents::Wargames::AwardVpAndEndGame.new

      assert_nil @game.hint
      assert_equal(-1, @game.victory_track.score)
      assert_equal USSR, @game.victory.winner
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

    def play_star_wars(discards:, holding:)
      @game.space_race.advance(US)

      discards.each do |card_ref|
        @game.discards << @game.cards.find_by_ref(card_ref)
      end

      start_action_round @game, US, holding: ["StarWars", *holding]

      assert_move_accepted @game, US, play_card(US, "StarWars", EVENT)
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
