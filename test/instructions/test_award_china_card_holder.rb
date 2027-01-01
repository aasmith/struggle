require "helper"

class InstructionTests::AwardChinaCardHolderTest < Struggle::Test

  # It doesn't matter if the card is face down.
  def test_holder_is_awarded_a_point
    { US => 1, USSR => -1 }.each do |player, score|
      game = Game.new
      game.china_card.transfer player
      game.china_card.use

      lines = lines_from(game) do
        game.engine.add_work_item Instructions::AwardChinaCardHolder.new
        game.hint
      end

      assert_equal score, game.victory_track.score

      assert_equal [
        "%4s is holding The China Card at the end of the game." % player,
        "%4s is awarded 1 Victory Points." % player
      ], lines
    end
  end

end
