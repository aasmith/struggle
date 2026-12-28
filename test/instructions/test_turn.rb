require "helper"

class InstructionTests::TurnTest < Struggle::Test

  def setup
    @game = Game.new
    @game.turn.start
    @game.action_round.start

    # Military ops are about to give the US enough points to win.
    @game.victory_track.award(US, 19)
    @game.military_ops.increment(US, 5)
  end

  def test_military_ops_are_awarded
    play_end_of_turn

    assert_equal US, @game.victory.winner
  end

  # See Ruling #7.
  def test_held_cards_are_checked_before_military_ops
    give_us "AsiaScoring"

    play_end_of_turn

    assert_equal USSR, @game.victory.winner
  end

  # Being able to discard a held card comes too late to help.
  def test_held_scoring_card_cannot_be_discarded
    6.times { @game.space_race.advance(US) }

    give_us "AsiaScoring"

    play_end_of_turn

    assert_equal USSR, @game.victory.winner
  end

  # Reaching Space Station gives the US another action round.
  def test_scoring_card_can_be_played_in_an_extra_action_round
    8.times { @game.space_race.advance(US) }

    give_us "AsiaScoring"

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 0)
    )

    play_headlines

    assert_move_accepted @game, US, Instructions::PlayCard.new(
      player: US, card_ref: "AsiaScoring", card_action: :event
    )

    assert_nil @game.hint
    assert_equal US, @game.victory.winner
  end

  # Also Ruling #7. A card isn't held until the action rounds are over.
  def test_can_win_in_an_action_round_with_a_scoring_card_in_hand
    give_us "AsiaScoring", "AnEvilEmpire"

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 1)
    )

    play_headlines

    assert_move_accepted @game, USSR, Instructions::Noop.new

    # Worth 1 VP
    assert_move_accepted @game, US, Instructions::PlayCard.new(
      player: US, card_ref: "AnEvilEmpire", card_action: :event
    )

    assert_nil @game.hint
    assert_equal US, @game.victory.winner
  end

  def give_us(*card_refs)
    card_refs.each do |card_ref|
      @game.hands.add(US, @game.cards.find_by_ref(card_ref))
    end
  end

  # A turn without any action rounds only has headlines before the end.
  def play_end_of_turn
    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 0)
    )

    play_headlines

    assert_nil @game.hint
  end

  # Neither of these do anything without other events being in effect.
  def play_headlines
    choose_headline @game, USSR, "Nato"
    choose_headline @game, US,   "Solidarity"
  end

end
