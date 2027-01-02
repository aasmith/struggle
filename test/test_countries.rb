require "helper"

class TestCountries < Struggle::Test

  def setup
    @countries = Countries.new(COUNTRY_DATA)
  end

  def test_data_loading
    peru = @countries.find("Peru")

    refute peru.battleground?
    refute peru.adjacent_superpower

    assert_equal "Peru", peru.name
    assert_equal 2, peru.stability
    assert_equal [SouthAmerica], peru.regions
    assert_equal %w(Ecuador Bolivia Chile), peru.neighbors

    poland = @countries.find("Poland")

    assert poland.battleground?

    assert_equal "Poland", poland.name
    assert_equal 3, poland.stability
    assert_equal [EE, EU], poland.regions.sort
    assert_equal USSR, poland.adjacent_superpower
    assert_equal ["Czechoslovakia", "East Germany"], poland.neighbors
  end

  def test_neighbors_work_both_ways
    missing = @countries.flat_map do |country|
      one_way = country.neighbors.reject do |name|
        @countries.find(name).neighbors.include?(country.name)
      end

      one_way.map { |name| "#{name} should have #{country.name}" }
    end

    assert_empty missing
  end

  # Anything that compares names, such as NATO, relies on there only being one way
  # to refer to a country.
  def test_find_needs_the_exact_name
    assert_equal "West Germany", @countries.find("West Germany").name

    ["west germany", "West", "West_Germany", :"West Germany", "", nil].
      each do |name|
        assert_raises(Countries::CountryNotFoundError) { @countries.find(name) }
      end
  end

  def test_dup
    d = @countries.dup

    refute_same d.find("Poland"), @countries.find("Poland"),
      "Each country should be duplicated"

    # It's one country, however it was found.
    [@countries, d].each do |countries|
      assert_same countries.find("Poland"), countries.detect { |c| c.name == "Poland" }
    end
  end

  # The order that they are in on the map, such as for a list of choices.
  def test_stay_in_order
    names = COUNTRY_DATA.map(&:first)

    assert_equal names, @countries.map(&:name)
    assert_equal names, @countries.dup.map(&:name)
  end
end
