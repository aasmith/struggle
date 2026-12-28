require "helper"

module CardEventTests
  class ColonialRearGuardsTest < Struggle::Test

    def setup
      @game = game_with_event("ColonialRearGuards")
    end

    def test_us_places_one_in_each_of_four_countries
      %w(Angola Kenya Burma Vietnam).each do |name|
        assert_move_accepted @game, US, add_influence(US, name)
      end

      assert_nil @game.hint
    end

    def test_only_one_per_country
      assert_move_accepted @game, US, add_influence(US, "Angola")
      assert_move_rejected @game, US, add_influence(US, "Angola")
    end

    def test_only_in_africa_and_southeast_asia
      %w(India Egypt France Chile).each do |name|
        assert_move_rejected @game, US, add_influence(US, name)
      end
    end

  end
end
