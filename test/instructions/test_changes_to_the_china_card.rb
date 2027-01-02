require "helper"

# The China Card isn't in anybody's hand, and both players can always see who has it. The
# log says whenever that changes, and when it can be played again.

class InstructionTests::ChangesToTheChinaCardTest < Struggle::Test

  I = Instructions

  def test_claimed_by_an_event
    assert_equal ["  US takes The China Card, face down."],
      lines_with(USSR, "face up", I::ClaimChinaCard.new(player: US, playable: false))

    assert_equal ["USSR takes The China Card, face up."],
      lines_with(US, "face down", I::ClaimChinaCard.new(player: USSR, playable: true))
  end

  # The USSR is given it during the setup, but nobody took it from them.
  def test_says_nothing_if_the_player_already_has_it
    assert_empty lines_with(
      USSR, "face up", I::ClaimChinaCard.new(player: USSR, playable: true)
    )
  end

  # This is what happens after it has been played.
  def test_surrendered
    assert_equal ["  US takes The China Card, face down."],
      lines_with(USSR, "face up", I::SurrenderChinaCard.new)
  end

  def test_face_up_again_at_the_end_of_the_turn
    assert_equal ["The China Card is face up again."],
      lines_with(US, "face down", I::FlipChinaCard.new)

    assert_empty lines_with(US, "face up", I::FlipChinaCard.new)
  end

  def lines_with(holder, side, instruction)
    game = Game.new
    game.china_card.holder   = holder
    game.china_card.playable = side == "face up"

    lines_from(game) do
      game.engine.add_work_item instruction
      game.hint
    end
  end

end
