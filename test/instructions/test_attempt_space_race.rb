require "helper"

class InstructionTests::AttemptSpaceRaceTest < Struggle::Test

  def setup
    @attempt = Instructions::AttemptSpaceRace.new(player: USSR)

    @race = SpaceRace.new

    @attempt.space_race = @race
  end

  def test_successful_roll_advances_space_race
    @attempt.die = OneSidedDie.new(2)

    instructions = @attempt.action

    advance = instructions.first

    assert_equal 1, @race.attempts(USSR)
    assert_equal 1, instructions.size

    assert_instance_of Instructions::AdvanceSpaceRace, advance

    assert_equal USSR, advance.player
    assert_equal 1, advance.amount
  end

  def test_fateful_roll_doesnt_advance_space_race
    @attempt.die = OneSidedDie.new(5)

    instructions = @attempt.action

    assert_equal 1, @race.attempts(USSR)
    assert_empty instructions
  end

  def test_spaced_card_is_discarded
    game = Game.new(die: OneSidedDie.new(5))
    game.hands.add(USSR, game.cards.find_by_ref("DuckAndCover"))

    space_card game, "DuckAndCover"

    assert_equal ["DuckAndCover"], game.discards.map(&:ref)
  end

  # If it was discarded, then it would end up being dealt into a hand.
  def test_spaced_china_card_goes_to_the_opponent
    game = Game.new(die: OneSidedDie.new(5))

    space_card game, "TheChinaCard"

    assert_empty game.discards

    assert_equal US, game.china_card.holder
    refute game.china_card.playable?
  end

  # Plays an entire action round for the USSR.
  def space_card(game, card_ref)
    game.engine.add_work_item(
      Instructions::PlayerActionRound.new(player: USSR)
    )

    assert_move_accepted game, USSR, Instructions::PlayCard.new(
      player: USSR, card_ref: card_ref, card_action: SPACE
    )

    assert_nil game.hint
  end
end
