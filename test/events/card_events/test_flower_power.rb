require "helper"

# See Ruling #9, and the assumptions about Flower Power in RULINGS.md.

module CardEventTests
  class FlowerPowerTest < Struggle::Test

    WAR_CARDS = %w(
      ArabIsraeliWar KoreanWar BrushWar IndoPakistaniWar IranIraqWar
    )

    def setup
      # Never rolls low enough to advance in the space race, but wins any war.
      @game = Game.new(die: OneSidedDie.new(6))
      put_in_effect @game, "FlowerPower", by: USSR
    end

    def test_ussr_gains_two_vp_for_every_war_card
      WAR_CARDS.each.with_index(1) do |card_ref, number|
        play US, card_ref, INFLUENCE

        assert_equal(-2 * number, @game.victory_track.score)
      end
    end

    # The war is worth 2 VP to the US, who would otherwise reach 20 VP first.
    def test_vp_is_awarded_before_the_event
      @game.victory_track.award(US, 18)

      play US, "IndoPakistaniWar", EVENT
      invade "Pakistan"

      assert_equal 18, @game.victory_track.score
      assert_nil @game.victory.winner
    end

    # Winning the war is worth another 2 VP to the USSR.
    def test_vp_is_only_awarded_once_for_both_halves_of_a_card
      play US, "KoreanWar", EVENT

      assert_equal(-4, @game.victory_track.score)

      assert_move_accepted @game, US, play_card(US, "KoreanWar", INFLUENCE)

      assert_equal(-4, @game.victory_track.score)
    end

    def test_applies_to_headlines
      @game.engine.add_work_item Instructions::HeadlinePhase.new

      # NATO doesn't do anything, as Marshall Plan hasn't been played.
      choose_headline @game, USSR, "Nato"
      choose_headline @game, US,   "IndoPakistaniWar"

      assert_equal(-2, @game.victory_track.score)
    end

    # The event of the war card is cancelled, see Ruling #9.
    def test_no_vp_for_a_war_card_played_with_un_intervention
      play US, "UnIntervention", EVENT, holding: "KoreanWar"

      assert_move_accepted @game, US, play_card(US, "KoreanWar", INFLUENCE)

      assert_equal 0, @game.victory_track.score
    end

    def test_un_intervention_only_affects_the_card_it_is_played_with
      play US, "UnIntervention", EVENT, holding: "Fidel"

      assert_move_accepted @game, US, play_card(US, "Fidel", INFLUENCE)
      2.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

      assert_nil @game.hint, "The action round should be over"

      play US, "KoreanWar", INFLUENCE

      assert_equal(-2, @game.victory_track.score)
    end

    # Even when it's the USSR who plays Star Wars.
    def test_applies_to_a_war_card_chosen_by_star_wars
      @game.space_race.advance(US)
      @game.discards << @game.cards.find_by_ref("IndoPakistaniWar")

      play USSR, "StarWars", EVENT

      assert_move_accepted @game, US, play_card(US, "IndoPakistaniWar", EVENT)

      assert_equal(-2, @game.victory_track.score)
    end

    def test_applies_to_a_war_card_drawn_by_grain_sales
      play USSR, "GrainSalesToSoviets", EVENT, holding: "KoreanWar"

      assert_move_accepted @game, US, play_card(US, "KoreanWar", INFLUENCE)

      assert_equal(-2, @game.victory_track.score)
    end

    # As above, the event of the war card is cancelled.
    def test_no_vp_for_a_drawn_war_card_played_with_un_intervention
      give_cards @game, USSR, "KoreanWar"

      play US, "GrainSalesToSoviets", EVENT, holding: "UnIntervention"

      assert_move_accepted @game, US, play_card(US, "UnIntervention", EVENT)
      assert_move_accepted @game, US, play_card(US, "KoreanWar", INFLUENCE)

      assert_equal 0, @game.victory_track.score
    end

    def test_applies_to_a_neutral_war_card_from_missile_envy
      give_cards @game, USSR, "IndoPakistaniWar"

      play US, "MissileEnvy", EVENT
      assert_equal(-2, @game.victory_track.score)
    end

    # The US only gets the operations, so the event doesn't happen. See Ruling #9.
    def test_no_vp_for_a_ussr_war_card_from_missile_envy
      give_cards @game, USSR, "KoreanWar"

      play US, "MissileEnvy", EVENT

      assert_move_accepted @game, US, Instructions::FreeMove.new(
        player: US, operation: :influence
      )

      assert_equal 0, @game.victory_track.score
    end

    def test_no_vp_when_the_war_card_is_discarded_for_quagmire
      put_in_effect @game, "Quagmire", by: USSR
      start_action_round @game, US, holding: %w(BrushWar)

      assert_move_accepted @game, US, discard(US, "BrushWar")

      assert_equal 0, @game.victory_track.score
    end

    def test_no_vp_when_the_war_card_is_spaced
      play US, "KoreanWar", SPACE

      assert_equal 0, @game.victory_track.score
    end

    def test_no_vp_when_the_ussr_plays_a_war_card
      play USSR, "BrushWar", INFLUENCE

      assert_equal 0, @game.victory_track.score
    end

    def test_no_vp_for_other_cards
      play US, "DuckAndCover", INFLUENCE

      assert_equal 0, @game.victory_track.score
    end

    # Also Ruling #9. Camp David Accords is worth 1 VP to the US.
    def test_camp_david_accords_only_affects_arab_israeli_war
      put_in_effect @game, "CampDavidAccords", by: US

      play US, "ArabIsraeliWar", INFLUENCE
      assert_equal 1, @game.victory_track.score

      play US, "KoreanWar", INFLUENCE
      assert_equal(-1, @game.victory_track.score)
    end

    # An Evil Empire is worth 1 VP to the US.
    def test_cancelled_by_an_evil_empire
      put_in_effect @game, "AnEvilEmpire", by: US

      play US, "BrushWar", INFLUENCE

      assert_equal 1, @game.victory_track.score
    end

    # The US can still play it for operations, so the event still comes up.
    def test_does_nothing_after_an_evil_empire
      @game = Game.new
      put_in_effect @game, "AnEvilEmpire", by: US

      play US, "FlowerPower", EVENT

      refute_includes @game.events_in_effect, "FlowerPower"
      assert_equal %w(FlowerPower), @game.discards.map(&:ref)
    end

    # Only makes the first move of the action round.
    def play(player, card_ref, card_action, holding: [])
      start_action_round @game, player, holding: [card_ref, *holding]

      assert_move_accepted @game, player,
        play_card(player, card_ref, card_action)
    end

    def invade(country_name)
      war = Events::CardEvents::IndoPakistaniWar::Invasion

      assert_move_accepted @game, US, war.new(country_name: country_name)
    end

  end
end
