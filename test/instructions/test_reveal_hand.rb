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
    lines  = []
    reveal = Instructions::RevealHand.new(player: player)

    reveal.define_singleton_method(:log) { |line| lines << line }

    @game.injector.inject(reveal)
    reveal.execute

    lines
  end

end
