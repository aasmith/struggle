require "helper"

module CardEventTests
  class EastEuropeanUnrestTest < Struggle::Test

    def setup
      @game = Game.new
      @game.engine.add_work_item Events::CardEvents::EastEuropeanUnrest.new
    end

    def test_removes_one_from_three_countries
      add_ussr_influence "Poland", "Hungary", "Romania", "Bulgaria"

      %w(Poland Hungary Romania).each { |name| remove_from name }

      assert_nil @game.hint, "Three countries is the limit"
    end

    def test_finishes_when_ussr_is_in_fewer_than_three_countries
      add_ussr_influence "Poland", "Hungary"

      %w(Poland Hungary).each { |name| remove_from name }

      assert_nil @game.hint, "The US has nothing left to remove"
    end

    def test_only_one_from_each_country_before_the_late_war
      add_ussr_influence "Poland", "Hungary"

      assert_move_rejected @game, US, remove_influence(USSR, "Poland", 2)

      remove_from "Poland"
      assert_move_rejected @game, US, remove_influence(USSR, "Poland", 1)
    end

    def test_only_in_eastern_europe
      add_ussr_influence "Poland", "France"

      assert_move_rejected @game, US, remove_influence(USSR, "France", 1)
    end

    def test_removes_two_from_three_countries_in_the_late_war
      start_late_war
      add_ussr_influence "Poland", "Hungary", "Romania", "Bulgaria"

      %w(Poland Hungary Romania).each do |name|
        assert_move_accepted @game, US, remove_influence(USSR, name, 2)
      end

      assert_nil @game.hint, "Three countries is the limit"
    end

    def test_no_more_than_two_from_each_country_in_the_late_war
      start_late_war
      add_ussr_influence "Poland"

      assert_move_rejected @game, US, remove_influence(USSR, "Poland", 3)
    end

    # There are six to remove in total, but not from a fourth country.
    def test_no_more_than_three_countries_in_the_late_war
      start_late_war
      add_ussr_influence "Poland", "Hungary", "Romania", "Bulgaria"

      %w(Poland Hungary Romania).each { |name| remove_from name }

      assert_move_rejected @game, US, remove_influence(USSR, "Bulgaria", 1)
      remove_from "Poland"
    end

    def start_late_war
      @game.turn.start
      7.times { @game.turn.advance }
    end

    def add_ussr_influence(*country_names)
      country_names.each do |name|
        @game.countries.find(name).add_influence(USSR, 3)
      end
    end

    def remove_from(country_name)
      assert_move_accepted @game, US, Instructions::RemoveInfluence.new(
        influence: USSR, amount: 1, country_name: country_name
      )
    end

  end
end
