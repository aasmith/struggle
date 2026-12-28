require "helper"

module CardEventTests
  class NasserTest < Struggle::Test

    def test_removes_half_of_us_influence_rounded_up
      # US influence before, and after
      { 0 => 0, 1 => 0, 2 => 1, 3 => 1, 4 => 2 }.each do |before, after|
        game = game_with_event("Nasser")
        game.countries.find("Egypt").add_influence(US, before)

        assert_nil game.hint

        assert_influence game, "Egypt", us: after, ussr: 2
      end
    end

  end
end
