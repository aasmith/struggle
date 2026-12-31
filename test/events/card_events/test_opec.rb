require "helper"

module CardEventTests
  class OpecTest < Struggle::Test

    def test_ussr_gets_one_vp_for_controlling_any_country_on_the_card
      ["Egypt", "Iran", "Libya", "Saudi Arabia", "Iraq", "Gulf States",
       "Venezuela"].each do |name|
        assert_equal(-1, score_region(Events::CardEvents::Opec, ussr: [name]),
          name)
      end
    end

    # Israel isn't on the list, and the US controls Egypt.
    def test_ussr_gets_the_total_for_every_country_it_controls
      game = play_with_control(
        Events::CardEvents::Opec,
          us: ["Egypt"],
        ussr: ["Libya", "Iran", "Iraq", "Israel"]
      )

      assert_equal(-3, game.victory_track.score)
      assert_equal %w(Opec), game.discards.map(&:ref)
    end

    def test_no_vp_without_control
      game = play_with_control(Events::CardEvents::Opec)

      assert_equal 0, game.victory_track.score
      assert_equal %w(Opec), game.discards.map(&:ref)
    end

  end
end
