require "helper"

# The bonus for being the only player to have reached Eagle/Bear has Landed,
# which is the sixth space of the space race.

class InstructionTests::DiscardHeldCardTest < Struggle::Test

  def setup
    @game = Game.new
    @game.engine.add_work_item Instructions::DiscardHeldCard.new

    6.times { @game.space_race.advance(US) }

    hold US,   "Fidel", "Comecon"
    hold USSR, "DuckAndCover"
  end

  def test_one_card_can_be_discarded
    assert_move_accepted @game, US, discard(US, "Fidel")

    assert_equal %w(Comecon), @game.hand(US).map(&:ref)
    assert_equal %w(Fidel),   @game.discards.map(&:ref)

    assert_nil @game.hint, "Should only be able to discard one card"
  end

  def test_player_can_pass
    assert_move_accepted @game, US, Instructions::Noop.new

    assert_equal %w(Fidel Comecon), @game.hand(US).map(&:ref)
    assert_empty @game.discards

    assert_nil @game.hint
  end

  def test_only_own_cards_can_be_discarded
    assert_move_rejected @game, US, discard(US, "DuckAndCover")
  end

  # The US is holding it, but it is never part of a hand.
  def test_china_card_cannot_be_discarded
    @game.china_card.transfer_ready_for_play(US)

    assert_move_rejected @game, US, discard(US, "TheChinaCard")
  end

  def test_opponent_cannot_discard
    assert_move_rejected @game, USSR, discard(USSR, "DuckAndCover")
    assert_move_rejected @game, USSR, Instructions::Noop.new
  end

  def test_nothing_happens_with_an_empty_hand
    @game.hands.clear(US)

    assert_nil @game.hint
  end

  def test_nothing_happens_once_both_have_reached_the_space
    6.times { @game.space_race.advance(USSR) }

    assert_nil @game.hint
  end

  def hold(player, *card_refs)
    card_refs.each do |card_ref|
      @game.hands.add(player, @game.cards.find_by_ref(card_ref))
    end
  end

  def discard(player, card_ref)
    Instructions::DiscardFromHand.new(player: player, card_ref: card_ref)
  end

end
