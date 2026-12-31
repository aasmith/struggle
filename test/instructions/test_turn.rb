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

  # The US has reached the sixth space, so has the bonuses from the second and
  # fourth spaces as well.
  def test_space_race_bonuses_are_cumulative
    # Never rolls low enough to advance in the space race.
    @game = Game.new(die: OneSidedDie.new(6))
    @game.turn.start
    @game.action_round.start

    6.times { @game.space_race.advance(US) }

    give_us "DuckAndCover", "Comecon", "Fidel"

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 2)
    )

    # Man in Earth Orbit: the USSR reveals first.
    choose_headline @game, USSR, "Nato"
    assert_equal "<Headlines: US: none, USSR: NATO>", @game.headlines.inspect
    choose_headline @game, US, "Solidarity"

    # Animal in Space: two attempts in one turn.
    %w(DuckAndCover Comecon).each do |card_ref|
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_move_accepted @game, US, Instructions::PlayCard.new(
        player: US, card_ref: card_ref, card_action: SPACE
      )
    end

    # Eagle/Bear has Landed: discard a held card.
    assert_move_accepted @game, US, Instructions::DiscardFromHand.new(
      player: US, card_ref: "Fidel"
    )

    assert_nil @game.hint
  end

  # The USSR has reached Space Station, and North Sea Oil does the same for the US.
  def test_ussr_goes_first_when_both_have_an_extra_action_round
    8.times { @game.space_race.advance(USSR) }
    put_in_effect @game, "NorthSeaOil", by: US

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 0)
    )

    # Man in Earth Orbit: the US reveals first.
    choose_headline @game, US,   "Solidarity"
    choose_headline @game, USSR, "Nato"

    assert_move_accepted @game, USSR, Instructions::Noop.new
    assert_move_accepted @game, US,   Instructions::Noop.new

    assert_nil @game.hint
  end

  def test_defcon_improves_at_the_start_of_the_turn
    @game.defcon.set(3)

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 0)
    )

    @game.hint

    assert_equal 4, @game.defcon.value
  end

  # So that the next turn starts afresh.
  def test_everything_is_reset_at_the_end_of_the_turn
    # Nobody is about to win this one.
    @game = Game.new
    @game.turn.start
    @game.action_round.start

    @game.military_ops.increment(US, 2)
    @game.space_race.attempt(US)
    @game.china_card.use

    @game.engine.add_work_item(
      Instructions::Turn.new(num_cards: 0, num_rounds: 1)
    )

    play_headlines

    assert_move_accepted @game, USSR, Instructions::Noop.new
    assert_move_accepted @game, US,   Instructions::Noop.new
    assert_nil @game.hint

    assert_equal 0, @game.military_ops.value(US)
    assert_equal 0, @game.space_race.attempts(US)
    assert_equal 1, @game.action_round.number
    assert_equal 2, @game.turn.number

    assert @game.china_card.playable?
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
