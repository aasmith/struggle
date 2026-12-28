require "helper"

class InstructionTests::RevealHeadlinesTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_both_cards_are_named_at_once
    choose USSR, "Fidel"
    choose US,   "DuckAndCover"

    assert_headlines "US: chosen, USSR: chosen"

    reveal

    assert_headlines "US: Duck and Cover, USSR: Fidel"
  end

  # Only checks that revealing one card keeps the other a secret. Who has to
  # choose first is up to the headline phase.
  def test_one_card_can_be_revealed_before_the_other_is_chosen
    choose USSR, "Fidel"
    reveal

    assert_headlines "US: waiting, USSR: Fidel"

    choose US, "DuckAndCover"

    assert_headlines "US: chosen, USSR: Fidel"

    reveal

    assert_headlines "US: Duck and Cover, USSR: Fidel"
  end

  def test_choice_for_the_next_turn_is_a_secret_again
    choose USSR, "Fidel"
    reveal

    choose USSR, "DuckAndCover"

    assert_headlines "US: waiting, USSR: chosen"
  end

  def assert_headlines(expected)
    assert_equal "<Headlines: #{expected}>", @game.headlines.inspect
  end

  def choose(player, card_ref)
    @game.hands.add(player, @game.cards.find_by_ref(card_ref))
    @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: player)

    assert_move_accepted @game, player, Instructions::ChooseHeadline.new(
      player: player, card_ref: card_ref
    )
  end

  def reveal
    @game.engine.add_work_item Instructions::RevealHeadlines.new
    @game.hint
  end

end
