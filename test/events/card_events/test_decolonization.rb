require "helper"

module CardEventTests
  class DecolonizationTest < Struggle::Test

    def setup
      @game = game_with_event("Decolonization")
    end

    def test_ussr_places_one_in_each_of_four_countries
      %w(Angola Kenya Burma Vietnam).each do |name|
        assert_move_accepted @game, USSR, add_influence(USSR, name)
      end

      assert_nil @game.hint
    end

    def test_only_one_per_country
      assert_move_accepted @game, USSR, add_influence(USSR, "Angola")
      assert_move_rejected @game, USSR, add_influence(USSR, "Angola")
    end

    def test_only_in_africa_and_southeast_asia
      %w(India Egypt France Chile).each do |name|
        assert_move_rejected @game, USSR, add_influence(USSR, name)
      end
    end

  end
end
