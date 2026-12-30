require "helper"

module CardEventTests
  class JuntaTest < Struggle::Test

    def setup
      # The USSR will roll a six. In a realignment, the US then rolls a one.
      @game = Game.new(die: ProgrammedDie.new(6, 1))

      @chile    = @game.countries.find("Chile")
      @honduras = @game.countries.find("Honduras")

      @honduras.add_influence(US, 2)

      @game.engine.add_work_item Events::CardEvents::Junta.new

      assert_move_accepted @game, USSR, Instructions::AddInfluence.new(
        influence: USSR, amount: 2, country_name: "Chile"
      )
    end

    def test_places_influence
      assert_equal 2, @chile.influence(USSR)
    end

    def test_free_coup
      assert_move_accepted @game, USSR, Instructions::Coup.new(
        player: USSR, country_name: "Honduras"
      )

      # 6 + 2 ops - double the stability of 2 = 4
      assert_equal 0, @honduras.influence(US)
      assert_equal 2, @honduras.influence(USSR)

      assert_nil @game.hint, "Should allow a single coup"
      assert_equal 0, @game.military_ops.value(USSR), "Free coups don't count"
    end

    def test_free_realignment
      assert_move_accepted @game, USSR, Instructions::Realignment.new(
        player: USSR, country_name: "Honduras"
      )

      assert_equal 0, @honduras.influence(US)

      assert_nil @game.hint, "Should be nowhere left to realign"
    end

    def test_can_decline_free_move
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_equal 2, @honduras.influence(US)

      assert_nil @game.hint
    end

  end
end
