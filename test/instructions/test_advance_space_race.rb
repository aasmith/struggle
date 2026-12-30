require "helper"

class InstructionTests::AdvanceSpaceRaceTest < Struggle::Test

  I = Instructions

  def setup
    @race = SpaceRace.new

    @advance = Instructions::AdvanceSpaceRace.new(
      player: USSR,
      amount: 1
    )

    @jump = Instructions::AdvanceSpaceRace.new(
      player: USSR,
      amount: 3
    )

    @advance.space_race = @race
    @jump.space_race = @race
  end

  def test_advance
    instructions = @advance.action

    assert_equal 1, @race.position(USSR)
    assert_equal 1, instructions.size

    assert_award_vp 2, USSR, instructions.first
  end

  def test_second_advancer_gets_lesser_reward
    @race.advance(US) # given the US has already advanced:

    instructions = @advance.action

    assert_equal 1, @race.position(USSR)
    assert_equal 1, instructions.size

    assert_award_vp 1, USSR, instructions.first
  end

  def test_multiple_advances_log_every_space
    @race.advance(US)

    lines = []
    @jump.define_singleton_method(:log) { |line| lines << line }
    @jump.action

    assert_equal [
      "USSR is second to reach 'Earth Satellite' (position 1) on the Space Race.",
      "USSR is first to reach 'Animal in Space' (position 2) on the Space Race.",
      "USSR is first to reach 'Man in Space' (position 3) on the Space Race."
    ], lines
  end

  def test_multiple_advances_only_gets_last_vp
    instructions = @jump.action

    assert_equal 1, instructions.count { |i| I::AwardVictoryPoints === i }

    vp_award = instructions.last

    assert_equal USSR, vp_award.player
    assert_equal 2,    vp_award.amount
  end

end
