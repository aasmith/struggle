require "helper"

module CardEventTests
  class JohnPaulIiElectedPopeTest < Struggle::Test

    def test_removes_two_ussr_influence
      assert_equal 2, ussr_influence_removed(3)
    end

    def test_removes_no_more_than_the_ussr_has
      assert_equal 1, ussr_influence_removed(1)
      assert_equal 0, ussr_influence_removed(0)
    end

    def ussr_influence_removed(ussr_influence)
      countries = Countries.new(generate_countries("Poland"))
      countries.find("Poland").add_influence(USSR, ussr_influence)

      event = Events::CardEvents::JohnPaulIiElectedPope.new
      event.countries = countries

      remove, * = event.execute

      assert_instance_of Instructions::RemoveInfluence, remove
      assert_equal USSR, remove.influence

      remove.amount
    end

  end
end
