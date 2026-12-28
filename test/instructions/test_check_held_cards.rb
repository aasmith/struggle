require "helper"

class InstructionTests::CheckHeldCardsTest < Struggle::Test

  def setup
    @hands = Hands.new

    @check = Instructions::CheckHeldCards.new
    @check.hands = @hands
  end

  def test_nothing_happens_without_a_held_scoring_card
    hold USSR, "DuckAndCover"
    hold US,   "Fidel"

    assert_nil @check.execute
  end

  def test_holder_of_scoring_card_loses
    hold US, "AsiaScoring"

    assert_winner USSR, @check.execute
  end

  def test_ussr_loses_when_both_hold_scoring_cards
    hold USSR, "EuropeScoring"
    hold US,   "AsiaScoring"

    assert_winner US, @check.execute
  end

  def hold(player, card_ref)
    @hands.add(player, TEST_CARDS.find_by_ref(card_ref))
  end

end
