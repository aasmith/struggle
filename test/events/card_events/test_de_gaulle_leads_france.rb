require "helper"

module CardEventTests
  class DeGaulleLeadsFranceTest < Struggle::Test

    def test_removes_two_us_influence
      assert_equal 2, us_influence_removed(3)
    end

    def test_removes_no_more_than_the_us_has
      assert_equal 1, us_influence_removed(1)
      assert_equal 0, us_influence_removed(0)
    end

    def us_influence_removed(us_influence)
      countries = Countries.new(generate_countries("France"))
      countries.find("France").add_influence(US, us_influence)

      event = Events::CardEvents::DeGaulleLeadsFrance.new
      event.countries = countries

      remove, * = event.execute

      assert_instance_of Instructions::RemoveInfluence, remove
      assert_equal US, remove.influence

      remove.amount
    end

  end
end
