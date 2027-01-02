require "helper"

module CardEventTests
  class AllianceForProgressTest < Struggle::Test

    def test_us_gets_one_vp_for_each_battleground_in_the_americas
      assert_equal 2, score(us: ["Mexico", "Chile"], ussr: ["Cuba"])
    end

    def test_other_countries_are_not_counted
      # Not a battleground, and not in the Americas
      assert_equal 0, score(us: ["Peru", "Italy"])
    end

    def test_is_removed_from_the_game
      [["Mexico"], []].each do |controlled|
        game = play_with_control(Events::CardEvents::AllianceForProgress, us: controlled)

        assert_equal %w(AllianceForProgress), game.removed.map(&:ref)
      end
    end

    def score(**controlled)
      event = Events::CardEvents::AllianceForProgress

      play_with_control(event, **controlled).victory_track.score
    end

  end
end
