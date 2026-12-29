require "helper"

module CardEventTests
  class FormosanResolutionTest < Struggle::Test

    def setup
      # Never rolls low enough to advance in the space race.
      @game = Game.new(die: OneSidedDie.new(6))
      put_in_effect @game, "FormosanResolution", by: US
    end

    def test_taiwan_is_a_battleground_when_the_us_controls_it
      control US, "Taiwan", "Thailand", "Malaysia"

      # 7 for domination, and 1 for each of the 2 battlegrounds
      assert_equal 9, score_asia
    end

    # Domination needs a country that isn't a battleground.
    def test_taiwan_no_longer_counts_as_a_non_battleground
      control US, "Taiwan", "Thailand"

      # 3 for presence, and 1 for each of the 2 battlegrounds
      assert_equal 5, score_asia
    end

    def test_no_effect_when_the_us_does_not_control_taiwan
      control USSR, "Taiwan"

      assert_equal(-3, score_asia)
    end

    def test_applies_to_final_scoring
      @game.china_card.transfer(US)
      control US, "Taiwan", "Thailand", "Malaysia"

      # 9 for Asia, and 1 for The China Card
      assert_equal 10, score(Instructions::FinalScoring.new)
    end

    def test_cancelled_when_the_us_plays_the_china_card
      @game.china_card.transfer_ready_for_play(US)
      play US, "TheChinaCard"

      refute_includes @game.events_in_effect, "FormosanResolution"

      control US, "Taiwan", "Thailand"

      # 7 for domination, and 1 for the battleground
      assert_equal 8, score_asia
    end

    # The card says "after", so not until its operations have been used.
    def test_stays_in_effect_until_the_china_card_has_been_played
      @game.china_card.transfer_ready_for_play(US)
      start_action_round @game, US

      assert_move_accepted @game, US, play_card(US, "TheChinaCard", INFLUENCE)
      assert_includes @game.events_in_effect, "FormosanResolution"

      4.times { assert_move_accepted @game, US, add_influence(US, "Canada") }
      refute_includes @game.events_in_effect, "FormosanResolution"
    end

    def test_not_cancelled_when_the_ussr_plays_the_china_card
      play USSR, "TheChinaCard"

      assert_includes @game.events_in_effect, "FormosanResolution"
    end

    def test_not_cancelled_when_the_us_plays_another_card
      @game.hands.add(US, @game.cards.find_by_ref("DuckAndCover"))
      play US, "DuckAndCover"

      assert_includes @game.events_in_effect, "FormosanResolution"
    end

    def control(player, *country_names)
      country_names.each { |name| take_control(@game, player, name) }
    end

    def score_asia
      score Events::CardEvents::AsiaScoring.new
    end

    def score(scoring)
      @game.engine.add_work_item scoring

      assert_nil @game.hint

      @game.victory_track.score
    end

    # Plays a card for an entire action round.
    def play(player, card_ref)
      @game.engine.add_work_item(
        Instructions::PlayerActionRound.new(player: player)
      )

      assert_move_accepted @game, player, Instructions::PlayCard.new(
        player: player, card_ref: card_ref, card_action: SPACE
      )

      assert_nil @game.hint
    end

  end
end
