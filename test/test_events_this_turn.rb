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

  def test_clear
    @events.add "Containment", US
    @events.clear

    assert_empty @events.affecting(US)
  end

end
