require "helper"

module CardEventTests
  class OlympicGamesTest < Struggle::Test

    # The USSR is the sponsor.
    def setup
      @game = game_with_event("OlympicGames")
    end

    # The sponsor rolls first, and adds two.

    def test_sponsor_wins_two_vp_with_the_higher_roll
      assert_equal(-2, score_after_rolling(3, 4))
    end

    def test_participant_wins_two_vp_with_the_higher_roll
      assert_equal 2, score_after_rolling(3, 6)
    end

    # The first two rolls are a tie. The sponsor then wins, whichever way a tie would
    # have gone.
    def test_ties_are_rolled_again
      assert_equal(-2, score_after_rolling(4, 6, 4, 1))
      assert_equal 2,  score_after_rolling(4, 6, 1, 6)
    end

    def score_after_rolling(*rolls)
      game = game_with_event("OlympicGames", die: ProgrammedDie.new(*rolls))

      assert_move_accepted game, US,
        Events::CardEvents::OlympicGames::Participate.new

      assert_nil game.hint

      game.victory_track.score
    end

    def test_boycott_gives_sponsor_a_free_move
      @game.countries.find("Honduras").add_influence(US, 1)

      boycott

      assert_equal 4, @game.defcon.value

      assert_move_accepted @game, USSR, free_move(:coup)

      assert_move_accepted @game, USSR, Instructions::Coup.new(
        player: USSR, country_name: "Honduras"
      )

      assert_nil @game.hint
    end

    def test_free_move_is_worth_four_ops
      boycott

      assert_move_accepted @game, USSR, free_move(:influence)
      assert_move_rejected @game, USSR, add_influence(USSR, "Poland", 5)
      assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 4)

      assert_nil @game.hint
    end

    # The boycott drops DEFCON to 4, which rules out Europe.
    def test_free_move_needs_somewhere_to_use_it
      @game.countries.find("Italy").add_influence(US, 1)

      boycott

      assert_move_rejected @game, USSR, free_move(:coup)
      assert_move_rejected @game, USSR, free_move(:realignment)
      assert_move_accepted @game, USSR, free_move(:influence)
    end

    def boycott
      assert_move_accepted @game, US,
        Events::CardEvents::OlympicGames::Boycott.new
    end

    def free_move(operation)
      Instructions::FreeMove.new(player: USSR, operation: operation)
    end

  end
end
