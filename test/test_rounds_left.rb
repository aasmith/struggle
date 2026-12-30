require "helper"

class RoundsLeftTest < Struggle::Test

  # The US plays last, so its final round of the turn isn't over yet.
  def test_includes_the_current_round
    game = Game.new
    game.turn.start
    game.action_round.start

    game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 2)
    )

    choose_headline game, USSR, "Nato"
    choose_headline game, US,   "Solidarity"

    rounds_left = []

    while arbitrator = game.hint
      rounds_left << [arbitrator.player, game.rounds_left.for(arbitrator.player)]

      assert_move_accepted game, arbitrator.player, Instructions::Noop.new
    end

    assert_equal [[USSR, 2], [US, 2], [USSR, 1], [US, 1]], rounds_left
  end

  # Until it has been played, or passed.
  def test_includes_an_extra_round
    game = Game.new
    put_in_effect game, "NorthSeaOil", by: US

    game.action_round.start
    game.action_round.total = 1

    assert_equal 2, game.rounds_left.for(US)
    assert_equal 1, game.rounds_left.for(USSR)

    game.action_round.advance

    assert_equal 1, game.rounds_left.for(US)
    assert_equal 0, game.rounds_left.for(USSR)
  end

end
