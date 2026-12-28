require "helper"

class InstructionTests::EndGameTest < Struggle::Test

  def test_play_stops
    game = Game.new
    game.start

    assert game.hint, "Should be waiting for a player"

    game.engine.add_work_item(
      Instructions::DeclareWinner.new(player: US, reason: "Test"),
      Instructions::EndGame.new
    )

    assert_nil game.hint, "Should not be waiting for anything"

    assert_equal US, game.victory.winner
  end

end
