require "helper"

module CardEventTests
  class SummitTest < Struggle::Test

    def test_highest_roll_gets_two_vp_and_may_change_defcon
      game = game_with_rolls(us: 3, ussr: 4)
      game.defcon.set(3)

      improve = Instructions::ImproveDefcon.new(amount: 1)

      assert_move_rejected game, US,   improve
      assert_move_accepted game, USSR, improve

      assert_nil game.hint

      assert_equal 4, game.defcon.value
      assert_equal(-2, game.victory_track.score)
    end

    def test_defcon_can_be_degraded
      game = game_with_rolls(us: 4, ussr: 3)

      assert_move_accepted game, US, Instructions::DegradeDefcon.new(cause: nil)

      assert_equal 4, game.defcon.value
    end

    def test_defcon_can_be_left_alone
      game = game_with_rolls(us: 4, ussr: 3)

      assert_move_accepted game, US, Instructions::Noop.new

      assert_equal 5, game.defcon.value
    end

    def test_nothing_happens_on_a_tie
      game = game_with_rolls(us: 3, ussr: 3)

      assert_nil game.hint

      assert_equal 0, game.victory_track.score
    end

    def test_rolls_are_increased_for_each_region_dominated_or_controlled
      game = game_with_rolls(us: 3, ussr: 4)

      # Domination of Africa and South America
      %w(Kenya Nigeria Peru Chile).each { |name| take_control(game, US, name) }

      game.hint

      assert_equal 2, game.victory_track.score, "The US has 5, the USSR has 4"
    end

    def game_with_rolls(us:, ussr:)
      game_with_event("Summit", die: ProgrammedDie.new(us, ussr))
    end

  end
end
