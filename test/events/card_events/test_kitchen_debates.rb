require "helper"

module CardEventTests
  class KitchenDebatesTest < Struggle::Test

    def test_us_gets_two_vp_with_more_battlegrounds
      game = play(us: %w(Italy France), ussr: %w(Poland))

      assert_equal 2, game.victory_track.score
      assert_equal %w(KitchenDebates), game.removed.map(&:ref)
    end

    def test_nothing_happens_when_the_ussr_has_more_battlegrounds
      assert_nothing_happens us: %w(Italy), ussr: %w(Poland Cuba)
    end

    def test_nothing_happens_when_both_have_the_same
      assert_nothing_happens us: %w(Italy), ussr: %w(Poland)
    end

    def test_other_countries_do_not_count
      assert_nothing_happens us: %w(Greece Turkey), ussr: %w(Hungary)
    end

    # The US has influence in Italy, but not enough to control it.
    def test_battlegrounds_have_to_be_controlled
      game = game_with_event("KitchenDebates")
      game.countries.find("Italy").add_influence(US, 1)
      game.hint

      assert_equal 0, game.victory_track.score
    end

    # The card isn't removed in this case. See the examples for rule 5.2.
    def assert_nothing_happens(**controlled)
      game = play(**controlled)

      assert_equal 0, game.victory_track.score
      assert_equal %w(KitchenDebates), game.discards.map(&:ref)
    end

    def play(**controlled)
      play_with_control(Events::CardEvents::KitchenDebates, **controlled)
    end

  end
end
