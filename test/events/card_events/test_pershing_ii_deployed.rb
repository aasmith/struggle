require "helper"

module CardEventTests
  class PershingIiDeployedTest < Struggle::Test

    def setup
      @game = game_with_event("PershingIiDeployed")
    end

    def test_ussr_is_awarded_one_vp
      @game.hint

      assert_equal(-1, @game.victory_track.score)
    end

    def test_ussr_removes_one_from_each_of_three_countries
      add_us_influence "France", "Italy", "Canada", "Norway"

      %w(France Italy Canada).each do |name|
        assert_move_accepted @game, USSR, remove_influence(US, name)
      end

      assert_nil @game.hint
    end

    # The card says "up to three"
    def test_can_stop_before_three_countries
      add_us_influence "France", "Italy", "Canada"

      assert_move_accepted @game, USSR, remove_influence(US, "France")
      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint

      assert_influence @game, "France", us: 1
      assert_influence @game, "Italy",  us: 2
    end

    def test_only_one_per_country
      add_us_influence "France", "Italy"

      assert_move_rejected @game, USSR, remove_influence(US, "France", 2)
      assert_move_accepted @game, USSR, remove_influence(US, "France")
      assert_move_rejected @game, USSR, remove_influence(US, "France")
    end

    def test_only_in_western_europe
      add_us_influence "France", "Poland"

      assert_move_rejected @game, USSR, remove_influence(US, "Poland")
    end

    def test_finishes_when_us_is_in_fewer_than_three_countries
      add_us_influence "France"

      assert_move_accepted @game, USSR, remove_influence(US, "France")

      assert_nil @game.hint, "The US is not in any other countries"
    end

    def add_us_influence(*country_names)
      country_names.each do |name|
        @game.countries.find(name).add_influence(US, 2)
      end
    end

  end
end
