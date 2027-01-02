require "helper"
require "stringio"
require "struggle/command_line"

# Which moves a player can take back by themselves, and why they both have to agree about
# the others. See SessionTest for how they do that.

class TakebacksTest < Struggle::Test

  def setup
    @file      = StringIO.new
    @record    = GameRecord.new(@file, seed: 1)
    @takebacks = CommandLine::Takebacks.new(@record)
  end

  def test_one_at_a_time_back_to_the_start
    place USSR, "Poland", 2
    place USSR, "Hungary", 4

    2.times do
      assert_free
      @takebacks.take_back
    end

    assert_empty @record.moves
    assert_influence @record.game, "Poland"

    # Nobody has seen any dice, so they can stay as they are.
    refute_includes last_line, "seed"
  end

  # It makes no difference that they can see their own hand.
  def test_free_while_the_same_player_decides
    place USSR, "Poland", 2
    @takebacks.shown_to USSR

    assert_free
  end

  # The keyboard was passed, but they haven't looked yet.
  def test_free_until_the_other_player_has_seen_it
    place USSR, "Poland", 6
    assert_free

    @takebacks.shown_to US
    assert_reason "the US has already seen it"

    # The next one can be taken back, but that's as far as it goes.
    place US, "Italy", 3
    assert_free

    @takebacks.take_back
    assert_reason "the US has already seen it"
  end

  def test_after_a_die_was_rolled
    up_to_the_action_round

    play USSR, card_for(USSR, SPACE), SPACE

    assert_reason "a die was rolled"

    # That's still why, even though it has been seen as well.
    @takebacks.shown_to US

    assert_reason "a die was rolled"
  end

  # Choosing the second headline reveals them both.
  def test_after_a_card_was_shown
    up_to_the_headlines

    headline USSR
    assert_free

    @takebacks.shown_to US
    headline US

    assert_reason "a secret card was shown"
  end

  # A move can lead to new cards, such as the last one of a turn. That only matters once
  # somebody has looked at them.
  def test_new_cards
    place USSR, "Poland", 2
    deal_cards_after_the_next_move
    place USSR, "Hungary", 2

    assert_free

    @takebacks.shown_to USSR

    assert_reason "the USSR has already seen their new cards"

    # They aren't new any more.
    place USSR, "Poland", 1
    @takebacks.shown_to USSR

    assert_free
  end

  # The cards go back as well, so there aren't any new ones to see.
  def test_taking_back_a_move_that_led_to_new_cards
    place USSR, "Poland", 2
    deal_cards_after_the_next_move
    place USSR, "Hungary", 2

    @takebacks.take_back
    @takebacks.shown_to USSR

    assert_free
  end

  # They could have seen anything before they stopped, and that goes for every move.
  def test_after_continuing_a_game
    place USSR, "Poland", 2
    place USSR, "Poland", 1

    @takebacks = CommandLine::Takebacks.new(@record)

    assert_reason "it was before the game was continued"

    place USSR, "Poland", 1
    assert_free

    @takebacks.take_back

    2.times do
      assert_reason "it was before the game was continued"
      @takebacks.take_back
    end

    assert_empty @record.moves
  end

  ## When they both agree

  # They know what the dice were going to be.
  def test_dice_are_different_afterwards
    place USSR, "Poland", 6
    @takebacks.shown_to US
    @takebacks.take_back

    assert_includes last_line, "seed"

    seeds = 2.times.map do
      place USSR, "Poland", 6
      @takebacks.shown_to US
      @takebacks.take_back

      last_line["seed"]
    end

    refute_equal(*seeds)
  end

  # The reason was for the move that isn't there any more.
  def test_next_move_is_free_again
    place USSR, "Poland", 6
    @takebacks.shown_to US
    @takebacks.take_back

    place USSR, "Hungary", 6

    assert_free
  end

  # Choosing a card for a coup doesn't give anything away. They already agreed to go back
  # past the roll that came after it.
  def test_move_before_it_is_free_again
    place USSR, "Poland", 2
    place USSR, "Hungary", 4
    @takebacks.shown_to US

    assert_reason "the US has already seen it"

    @takebacks.take_back
    @takebacks.shown_to USSR

    assert_free
  end

  ## Helpers

  def assert_free
    assert_nil @takebacks.reason
  end

  def assert_reason(reason)
    assert_equal reason, @takebacks.reason
  end

  def last_line
    JSON.parse(@file.string.lines.last)
  end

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

  def deal_cards_after_the_next_move
    @record.game.define_singleton_method(:accept) do |move|
      super(move)

      engine.add_work_item Instructions::DealCards.new(target: 9)
      hint
    end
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
