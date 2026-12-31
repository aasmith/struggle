require "helper"

class InstructionTests::RevealHandTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_names_every_card_in_the_hand
    give_cards @game, US,   "Fidel", "Nato"
    give_cards @game, USSR, "Comecon"

    assert_equal ["  US reveals their hand: Fidel, NATO"], reveal(US)
  end

  def test_empty_hand
    assert_equal ["USSR has no cards to reveal."], reveal(USSR)
  end

  # Returns what is written to the log.
  def reveal(player)
    @game.engine.add_work_item Instructions::RevealHand.new(player: player)

    lines_from(@game) { @game.hint }
  end

end
