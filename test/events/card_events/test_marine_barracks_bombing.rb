require "helper"

module CardEventTests
  class MarineBarracksBombingTest < Struggle::Test

    def setup
      @game = Game.new

      @lebanon = @game.countries.find("Lebanon")
      @israel  = @game.countries.find("Israel")

      @lebanon.add_influence(US, 3)

      @game.engine.add_work_item Events::CardEvents::MarineBarracksBombing.new
    end

    def test_removes_two_more_from_middle_east
      @israel.add_influence(US, 3)

      assert_move_accepted @game, USSR, Instructions::RemoveInfluence.new(
        influence: US, amount: 2, country_name: "Israel"
      )

      assert_equal 0, @lebanon.influence(US)
      assert_equal 1, @israel.influence(US)

      assert_nil @game.hint
    end

    # Turkey is next to Syria, but is in Europe.
    def test_only_in_the_middle_east
      @israel.add_influence(US, 1)
      @game.countries.find("Turkey").add_influence(US, 1)

      assert_move_rejected @game, USSR, remove_influence(US, "Turkey")
      assert_move_accepted @game, USSR, remove_influence(US, "Israel")
    end

    def test_finishes_when_only_lebanon_had_influence
      assert_nil @game.hint, "The USSR has nothing left to remove"

      assert_equal 0, @lebanon.influence(US)
    end

  end
end
