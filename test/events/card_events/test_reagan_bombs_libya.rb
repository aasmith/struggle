require "helper"

module CardEventTests
  class ReaganBombsLibyaTest < Struggle::Test

    def test_us_gets_one_vp_for_every_two_ussr_influence_in_libya
      # USSR influence, and points for the US
      { 0 => 0, 1 => 0, 2 => 1, 3 => 1, 4 => 2, 5 => 2 }.each do |influence, vp|
        game = game_with_event("ReaganBombsLibya")
        game.countries.find("Libya").add_influence(USSR, influence)

        assert_nil game.hint

        assert_equal vp, game.victory_track.score
      end
    end

  end
end
