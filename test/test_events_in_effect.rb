require "helper"

class TestEventsInEffect < Struggle::Test

  def setup
    @e = EventsInEffect.new([:a])
  end

  def test_initialize
    e = EventsInEffect.new
    refute e.any?

    e = EventsInEffect.new([:a, :b])
    assert_equal %i(a b), e.to_a
  end

  def test_add
    @e.add :b
    assert @e.include? :b
  end

  def test_remove
    assert @e.include? :a
    @e.remove :a
    refute @e.include? :a
  end

  # In the order that they were placed in effect.
  def test_effects
    @e.add :b, effect: "Something"
    @e.add :c, effect: "Something else"
    @e.remove :b

    assert_equal({ a: nil, c: "Something else" }, @e.effects)
  end

  def test_modifiers
    modifier = ScoringModifier.new

    @e.add :b, modifier
    assert_equal [modifier], @e.modifiers(ScoringModifier)

    @e.remove :b
    assert_empty @e.modifiers(ScoringModifier)
  end

end

