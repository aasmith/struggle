require "helper"

module CardEventTests
  class KoreanWarTest < Struggle::Test

    def test_lost_on_three
      game = play(roll: 3)

      assert_influence game, "South Korea", us: 2

      assert_equal 0, game.victory_track.score
      assert_equal 2, game.military_ops.value(USSR)
    end

    def test_won_on_four
      game = play(roll: 4)

      assert_influence game, "South Korea", ussr: 2

      assert_equal(-2, game.victory_track.score)
      assert_equal 2, game.military_ops.value(USSR)
    end

    def test_us_controlled_neighbors_reduce_the_roll
      neighbors = %w(Japan Taiwan)

      refute won? play(roll: 5, us_controls: neighbors)
      assert won? play(roll: 6, us_controls: neighbors)
    end

    def test_us_control_of_south_korea_does_not_reduce_the_roll
      assert won? play(roll: 4, us_controls: ["South Korea"])
    end

    # The US always has some influence in South Korea to begin with.
    def play(roll:, us_controls: [])
      game = game_with_event("KoreanWar", die: OneSidedDie.new(roll))
      game.countries.find("South Korea").add_influence(US, 2)

      us_controls.each { |name| take_control(game, US, name) }

      assert_nil game.hint

      game
    end

    def won?(game)
      game.countries.find("South Korea").presence?(USSR)
    end

  end
end
