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

    def test_finishes_when_only_lebanon_had_influence
      assert_nil @game.hint, "The USSR has nothing left to remove"

      assert_equal 0, @lebanon.influence(US)
    end

  end
end
