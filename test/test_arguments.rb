require "helper"

class ArgumentsTest < Struggle::Test

  def test_arguments
    target = Target.new(a: 1, b: 2)

    assert_equal 1, target.a
    assert_equal 2, target.b
  end

  def test_arguments_are_listed
    assert_equal %i(a b), Target.arguments
    assert_empty Class.new.arguments
  end

  def test_arguments_are_inherited
    child = Class.new(Target) { fancy_accessor :b, :c }

    assert_equal %i(a b c), child.arguments
    assert_equal %i(a b),   Target.arguments, "Parent should be left alone"

    assert_equal %i(a b), Class.new(Target).arguments,
      "Children without their own arguments should still inherit"
  end

  # The country used to be missing.
  def test_war_says_which_country_was_invaded
    invasion = Events::CardEvents::BrushWar::Invasion.new(country_name: "Haiti")

    assert_includes invasion.inspect, 'country_name: "Haiti"'
  end

  class Target
    fancy_accessor :a, :b

    def initialize(a:, b:)
      self.a = a
      self.b = b
    end
  end

end
