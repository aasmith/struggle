require "helper"

module CardEventTests
  class PuppetGovernmentsTest < Struggle::Test

    def setup
      @game = game_with_event("PuppetGovernments")
    end

    def test_us_places_one_in_each_of_three_countries
      %w(Chile Kenya Poland).each do |name|
        assert_move_accepted @game, US, add_influence(US, name)
      end

      assert_nil @game.hint
    end

    def test_only_one_per_country
      assert_move_accepted @game, US, add_influence(US, "Chile")
      assert_move_rejected @game, US, add_influence(US, "Chile")
    end

    def test_only_in_countries_without_any_influence
      @game.countries.find("Chile").add_influence(US,   1)
      @game.countries.find("Kenya").add_influence(USSR, 1)

      assert_move_rejected @game, US, add_influence(US, "Chile")
      assert_move_rejected @game, US, add_influence(US, "Kenya")
    end

    def test_can_decline
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_nil @game.hint
    end

    def test_cannot_stop_short_of_three_countries
      assert_move_accepted @game, US, add_influence(US, "Chile")
      assert_move_accepted @game, US, add_influence(US, "Kenya")

      assert_move_rejected @game, US, Instructions::Noop.new
    end

    def test_finishes_when_there_are_fewer_than_three_countries
      empty = %w(Chile Kenya)

      @game.countries.each do |country|
        country.add_influence(USSR, 1) unless empty.include?(country.name)
      end

      empty.each do |name|
        assert_move_accepted @game, US, add_influence(US, name)
      end

      assert_nil @game.hint, "All of the other countries have influence"
    end

  end
end
