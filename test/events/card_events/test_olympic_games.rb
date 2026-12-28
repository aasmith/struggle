require "helper"

module CardEventTests
  class OlympicGamesTest < Struggle::Test

    def setup
      @game = Game.new
      @game.engine.add_work_item Events::CardEvents::OlympicGames.new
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

    # The boycott drops DEFCON to 4, which rules out Europe.
    def test_free_move_needs_somewhere_to_use_it
      @game.countries.find("Italy").add_influence(US, 1)

      boycott

      assert_move_rejected @game, USSR, free_move(:coup)
      assert_move_rejected @game, USSR, free_move(:realignment)
      assert_move_accepted @game, USSR, free_move(:influence)
    end

    def boycott
      assert_move_accepted @game, US, Instructions::BoycottOlympicGames.new
    end

    def free_move(operation)
      Instructions::FreeMove.new(player: USSR, operation: operation)
    end

  end
end
