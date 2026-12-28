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

  # The first attempt reaches Animal in Space, which allows for another.
  def test_second_attempt_can_be_used_in_the_turn_it_is_gained
    game = Game.new(die: OneSidedDie.new(1))
    game.space_race.advance(USSR)

    %w(DuckAndCover Comecon Fidel).each do |card_ref|
      game.hands.add(USSR, game.cards.find_by_ref(card_ref))
    end

    space_card game, "DuckAndCover"
    space_card game, "Comecon"

    assert_equal 3, game.space_race.position(USSR)

    start_action_round game
    assert_move_rejected game, USSR, space("Fidel")
  end

  # Plays an entire action round for the USSR.
  def space_card(game, card_ref)
    start_action_round game

    assert_move_accepted game, USSR, space(card_ref)

    assert_nil game.hint
  end

  def start_action_round(game)
    game.engine.add_work_item(
      Instructions::PlayerActionRound.new(player: USSR)
    )
  end

  def space(card_ref)
    Instructions::PlayCard.new(
      player: USSR, card_ref: card_ref, card_action: SPACE
    )
  end
end
