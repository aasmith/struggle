require "helper"
require "stringio"
require "struggle/command_line"

# Which moves can be taken back. See SessionTest for how a player does that.

class TakebacksTest < Struggle::Test

  def setup
    @record    = GameRecord.new(StringIO.new, seed: 1)
    @takebacks = CommandLine::Takebacks.new(@record)
  end

  def test_nothing_yet
    assert_equal "There is nothing to take back", @takebacks.problem
  end

  def test_one_at_a_time_back_to_the_start
    place USSR, "Poland", 2
    place USSR, "Hungary", 4

    2.times do
      assert_nil @takebacks.problem
      assert @takebacks.take_back
    end

    assert_influence @record.game, "Poland"
    assert_equal "There is nothing to take back", @takebacks.problem
  end

  # It makes no difference that they can see their own hand.
  def test_still_possible_while_the_same_player_decides
    place USSR, "Poland", 2
    @takebacks.shown_to USSR

    assert_nil @takebacks.problem
  end

  # The keyboard was passed, but they haven't looked yet.
  def test_until_the_other_player_has_seen_it
    place USSR, "Poland", 6

    assert_nil @takebacks.problem

    @takebacks.shown_to US

    assert_equal "You can't take that back, as the US has already seen it",
      @takebacks.problem

    # The next one can be taken back, but that's as far as it goes.
    place US, "Italy", 3

    assert_nil @takebacks.problem
    @takebacks.take_back
    assert_match(/the US has already seen it/, @takebacks.problem)
  end

  def test_after_a_die_was_rolled
    up_to_the_action_round

    play USSR, card_for(USSR, SPACE), SPACE

    assert_equal "You can't take that back, as a die was rolled", @takebacks.problem
  end

  # Choosing the second headline reveals them both.
  def test_after_a_card_was_shown
    up_to_the_headlines

    headline USSR
    assert_nil @takebacks.problem

    @takebacks.shown_to US
    headline US

    assert_match(/as a (secret card was shown|die was rolled)/, @takebacks.problem)
  end

  # A move can lead to new cards, such as the last one of a turn. That only matters once
  # somebody has looked at them.
  def test_new_cards
    place USSR, "Poland", 2

    @record.game.define_singleton_method(:accept) do |move|
      super(move)

      engine.add_work_item Instructions::DealCards.new(target: 9)
      hint
    end

    place USSR, "Hungary", 2

    assert_nil @takebacks.problem

    @takebacks.shown_to USSR

    assert_equal "You can't take that back, as the USSR has already seen their new cards",
      @takebacks.problem

    # They aren't new any more.
    place USSR, "Poland", 1
    @takebacks.shown_to USSR

    assert_nil @takebacks.problem
  end

  # The cards go back as well, so there aren't any new ones to see.
  def test_taking_back_a_move_that_led_to_new_cards
    place USSR, "Poland", 2

    @record.game.define_singleton_method(:accept) do |move|
      super(move)

      engine.add_work_item Instructions::DealCards.new(target: 9)
      hint
    end

    place USSR, "Hungary", 2

    @takebacks.take_back
    @takebacks.shown_to USSR

    assert_nil @takebacks.problem
  end

  # They could have seen anything before they stopped.
  def test_after_continuing_a_game
    place USSR, "Poland", 2

    @takebacks = CommandLine::Takebacks.new(@record)

    assert_equal "You can't take that back, as it was before the game was continued",
      @takebacks.problem

    place USSR, "Poland", 1

    assert_nil @takebacks.problem
  end

  ## Helpers

  def make(player, instruction)
    move = Move.new(player: player, instruction: instruction)

    @takebacks.make move

    assert move.executed?, "Should be accepted: #{move}"
  end

  def place(player, country_name, amount)
    make player, add_influence(player, country_name, amount)
  end

  def play(player, card, card_action)
    make player, play_card(player, card.ref, card_action)
  end

  def headline(player)
    card = @record.game.hand(player).find { |possible| !possible.prevent_in_headline? }

    make player, Instructions::ChooseHeadline.new(player: player, card_ref: card.ref)
  end

  def up_to_the_headlines
    place USSR, "Poland", 6
    place US,   "Italy", 7
  end

  # Starts an action round in the middle of the setup, so that it doesn't depend on which
  # headlines there are.
  def up_to_the_action_round
    @record.game.hint
    start_action_round @record.game, USSR
  end

  # A card that the player can use for this.
  def card_for(player, card_action)
    @record.game.hand(player).find do |card|
      @record.game.engine.accepts?(
        Move.new(player: player, instruction: play_card(player, card.ref, card_action))
      )
    end
  end

end
