require "helper"

class InstructionTests::FinalScoringTest < Struggle::Test

  def test_china_card_holder_is_awarded_one_vp
    game = Game.new
    game.china_card.transfer(US)

    game.engine.add_work_item Instructions::FinalScoring.new

    assert_nil game.hint
    assert_equal 1, game.victory_track.score
  end

end
