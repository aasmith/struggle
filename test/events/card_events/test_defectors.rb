require "helper"

module CardEventTests
  class DefectorsTest < Struggle::Test

    def setup
      # Never rolls low enough to advance in the space race.
      @game = Game.new(die: OneSidedDie.new(6))
    end

    # Comecon is worth more, but Defectors always goes first.
    def test_cancels_the_ussr_headline
      play_headlines ussr: "Comecon", us: "Defectors"

      assert_equal %w(Comecon Defectors), @game.discards.map(&:ref)
      assert_empty @game.removed

      assert_equal 0, @game.victory_track.score
    end

    def test_does_nothing_when_it_is_the_ussr_headline
      play_headlines ussr: "Defectors", us: "Fidel"

      assert_equal %w(Defectors), @game.discards.map(&:ref)
      assert_equal 0, @game.victory_track.score

      # The US headline still happens.
      assert_influence @game, "Cuba", ussr: 3
    end

    def test_cancels_the_ussr_headline_when_drawn_by_five_year_plan
      hold USSR, "Defectors"

      play_headlines ussr: "Fidel", us: "FiveYearPlan"

      assert_equal %w(Defectors Fidel FiveYearPlan),
        @game.discards.map(&:ref).sort

      assert_influence @game, "Cuba"
      assert_equal 0, @game.victory_track.score
    end

    def test_us_gains_a_point_in_a_ussr_action_round
      play_action_round USSR, "Defectors", EVENT, INFLUENCE

      assert_equal 1, @game.victory_track.score
    end

    # See Ruling #8.
    def test_us_gains_a_point_when_the_ussr_draws_it_with_five_year_plan
      hold USSR, "Defectors"

      play_action_round USSR, "FiveYearPlan", EVENT, INFLUENCE

      assert_equal 1, @game.victory_track.score
      assert_includes @game.discards.map(&:ref), "Defectors"
    end

    def test_does_nothing_when_the_us_draws_it_with_five_year_plan
      hold USSR, "Defectors"

      play_action_round US, "FiveYearPlan", EVENT

      assert_equal 0, @game.victory_track.score
      assert_includes @game.discards.map(&:ref), "Defectors"
    end

    def test_does_nothing_when_spaced
      play_action_round USSR, "Defectors", SPACE

      assert_equal 0, @game.victory_track.score
    end

    def test_does_nothing_in_a_us_action_round
      play_action_round US, "Defectors", EVENT

      assert_equal %w(Defectors), @game.discards.map(&:ref)
      assert_equal 0, @game.victory_track.score
    end

    def hold(player, card_ref)
      @game.hands.add(player, @game.cards.find_by_ref(card_ref))
    end

    def play_headlines(ussr:, us:)
      @game.engine.add_work_item Instructions::HeadlinePhase.new

      choose_headline @game, USSR, ussr
      choose_headline @game, US,   us

      assert_nil @game.hint, "Both headlines should be over"
    end

    def play_action_round(player, card_ref, *card_actions)
      hold player, card_ref

      @game.engine.add_work_item(
        Instructions::PlayerActionRound.new(player: player)
      )

      card_actions.each do |card_action|
        assert_move_accepted @game, player, Instructions::PlayCard.new(
          player: player, card_ref: card_ref, card_action: card_action
        )
      end
    end

  end
end
