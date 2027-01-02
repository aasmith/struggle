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

    @jump.action

    assert_equal [
      "USSR is second to reach 'Earth Satellite' (position 1) on the Space Race.",
      "USSR is first to reach 'Animal in Space' (position 2) on the Space Race.",
      "Until the US gets there too, the USSR can make two attempts on the Space Race " \
        "each turn.",
      "USSR is first to reach 'Man in Space' (position 3) on the Space Race."
    ], @jump.game_log.lines
  end

  # The name of a space doesn't say what it's for.
  def test_bonuses_are_explained
    {
      2 => "make two attempts on the Space Race each turn",
      4 => "see its opponent's headline before choosing its own",
      6 => "discard a card that it's still holding at the end of each turn",
      8 => "play an extra action round each turn"
    }.each do |position, bonus|
      race = SpaceRace.new
      (position - 1).times { [US, USSR].each { |player| race.advance(player) } }

      assert_equal "Until the USSR gets there too, the US can #{bonus}.",
        advance(race, US).last

      # Nobody has it now.
      assert_equal "The US can no longer #{bonus}.", advance(race, USSR).last
    end
  end

  # These are only worth points, which are in the log already.
  def test_spaces_without_a_bonus
    race = SpaceRace.new

    (1..8).each do |position|
      lines = [*advance(race, US), *advance(race, USSR)]

      assert_equal position.even? ? 4 : 2, lines.size, "Position #{position}"
    end
  end

  def test_multiple_advances_only_gets_last_vp
    instructions = @jump.action

    assert_equal 1, instructions.count { |i| I::AwardVictoryPoints === i }

    vp_award = instructions.last

    assert_equal USSR, vp_award.player
    assert_equal 2,    vp_award.amount
  end

  # Moves the player on by one space. Returns what the log says about it.
  def advance(race, player)
    instruction = I::AdvanceSpaceRace.new(player: player, amount: 1)
    instruction.space_race = race
    instruction.action

    instruction.game_log.lines
  end

end
