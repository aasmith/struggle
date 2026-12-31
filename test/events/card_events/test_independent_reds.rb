require "helper"

module CardEventTests
  class IndependentRedsTest < Struggle::Test

    def setup
      @game = game_with_event("IndependentReds")
    end

    def test_us_adds_enough_to_equal_the_ussr_in_one_country
      influence "Bulgaria", us: 1, ussr: 3
      influence "Hungary",  ussr: 1

      assert_move_rejected @game, US, add_influence(US, "Bulgaria", 3)
      assert_move_accepted @game, US, add_influence(US, "Bulgaria", 2)

      assert_nil @game.hint, "Should only be able to choose one country"

      assert_influence @game, "Bulgaria", us: 3, ussr: 3
      assert_influence @game, "Hungary",  us: 0, ussr: 1
    end

    def test_us_can_choose_any_country_on_the_card
      %w(Yugoslavia Romania Bulgaria Hungary Czechoslovakia).each do |name|
        @game = game_with_event("IndependentReds")
        influence name, ussr: 1

        assert_move_accepted @game, US, add_influence(US, name)
      end
    end

    def test_us_has_to_choose_if_it_can
      influence "Bulgaria", ussr: 1

      assert_equal US, @game.hint.player

      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_rejected @game, USSR, add_influence(USSR, "Bulgaria")
    end

    def test_not_in_other_countries
      influence "Bulgaria", ussr: 1
      influence "Poland",   ussr: 1

      assert_move_rejected @game, US, add_influence(US, "Poland")
    end

    def test_nothing_to_choose_when_the_ussr_is_not_ahead
      influence "Romania", us: 1, ussr: 1
      influence "Hungary", us: 1

      assert_nil @game.hint
      assert_equal %w(IndependentReds), @game.removed.map(&:ref)
    end

    def influence(country_name, us: 0, ussr: 0)
      country = @game.countries.find(country_name)

      country.add_influence(US,   us)
      country.add_influence(USSR, ussr)
    end

  end
end
