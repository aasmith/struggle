require "helper"

module CardEventTests
  class IndoPakistaniWarTest < Struggle::Test

    Invasion = Events::CardEvents::IndoPakistaniWar::Invasion

    def test_lost_on_three
      result = invade(Invasion, "Pakistan", roll: 3)

      assert_war_loss "Pakistan", result, military_ops: 2
    end

    def test_won_on_four
      result = invade(Invasion, "Pakistan", roll: 4)

      assert_war_victory "Pakistan", result, vp: 2, military_ops: 2
    end

    def test_only_in_india_or_pakistan
      %w(India Pakistan).each do |name|
        game = game_with_event("IndoPakistaniWar")

        assert_move_rejected game, USSR, war("Burma")
        assert_move_accepted game, USSR, war(name)

        assert_nil game.hint, "Should only be able to invade once"
      end
    end

    def war(country_name)
      Invasion.new(country_name: country_name)
    end

  end
end
