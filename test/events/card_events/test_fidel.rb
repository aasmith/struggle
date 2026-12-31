require "helper"

module CardEventTests
  class FidelTest < Struggle::Test

    def test_replaces_us_influence_with_ussr_control
      cuba = play_with_influence(us: 2, ussr: 0)

      assert_equal 0, cuba.influence(US)
      assert_equal 3, cuba.influence(USSR)
    end

    def test_only_adds_enough_for_control
      [1, 2].each do |ussr|
        cuba = play_with_influence(us: 2, ussr: ussr)

        assert_equal 0, cuba.influence(US)
        assert_equal 3, cuba.influence(USSR)
      end
    end

    def test_adds_nothing_when_ussr_has_enough_for_control
      cuba = play_with_influence(us: 2, ussr: 4)

      assert_equal 0, cuba.influence(US)
      assert_equal 4, cuba.influence(USSR)
    end

    def play_with_influence(us:, ussr:)
      game = Game.new

      cuba = game.countries.find("Cuba")
      cuba.add_influence(US,   us)
      cuba.add_influence(USSR, ussr)

      game.engine.add_work_item Events::CardEvents::Fidel.new
      game.hint

      cuba
    end

  end
end
