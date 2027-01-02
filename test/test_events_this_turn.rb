require "helper"

class TestEventsThisTurn < Struggle::Test

  def setup
    @events = EventsThisTurn.new
  end

  def test_events_only_affect_the_given_player
    @events.add "Containment", US

    assert_equal %w(Containment), @events.affecting(US)
    assert_empty @events.affecting(USSR)
  end

  # Red Scare can be played again in the same turn, by either player.
  def test_every_play_is_counted
    @events.add "RedScarePurge", USSR
    @events.add "RedScarePurge", US
    @events.add "RedScarePurge", USSR

    assert_equal %w(RedScarePurge RedScarePurge), @events.affecting(USSR)
    assert_equal %w(RedScarePurge), @events.affecting(US)
  end

  def test_effects_for_a_player
    @events.add "Containment", US, effect: "More"
    @events.add "RedScarePurge", US, effect: "Less"
    @events.add "RedScarePurge", US, effect: "Less"
    @events.add "BrezhnevDoctrine", USSR, effect: "More as well"

    assert_equal [
      %w(Containment More), %w(RedScarePurge Less), %w(RedScarePurge Less)
    ], @events.effects(US)
  end

  def test_finds_modifiers_of_one_type_for_a_player
    coup = CoupModifier.new(amount: 1)

    @events.add "NorthSeaOil", US
    @events.add "IranContraScandal", US, RealignmentModifier.new(amount: -1)
    @events.add "LatinAmericanDeathSquads", US, coup
    @events.add "LatinAmericanDeathSquads", USSR, CoupModifier.new(amount: -1)

    assert_equal [coup], @events.modifiers(US, CoupModifier)
  end

  def test_remove
    @events.add "SaltNegotiations", US
    @events.add "SaltNegotiations", USSR
    @events.add "Containment", US

    @events.remove "SaltNegotiations"

    assert_equal %w(Containment), @events.affecting(US)
    assert_empty @events.affecting(USSR)
  end

  def test_clear
    @events.add "Containment", US
    @events.clear

    assert_empty @events.affecting(US)
  end

end
