require "helper"
require "game_checks"

# A check that never fails is no use, so these break a game on purpose. Random games
# are what show that nothing is wrong with a normal one. See RandomPlayTest.

class GameChecksTest < Struggle::Test

  def setup
    @game = Game.new
    @game.start

    # Waits for the USSR to place its first influence.
    @arbitrator = @game.hint
    @checks = GameChecks.new(@game)
  end

  def test_nothing_is_wrong_with_a_new_game
    before = @checks.snapshot

    @checks.before_move(@arbitrator)
    @checks.after_move
    @checks.after_rejected_move(before)

    assert_equal before, @checks.snapshot
  end

  ## Cards

  def test_card_in_two_places
    card = @game.hand(US).first
    @game.discards << card

    assert_broken "#{card.ref} is in the US hand and the discards"
  end

  def test_card_twice_in_the_same_place
    card = @game.hand(US).first
    @game.hands.add(US, card)

    assert_broken "#{card.ref} is in the US hand and the US hand"
  end

  def test_missing_card
    card = @game.hand(US).first
    @game.hands.remove(US, card)

    assert_broken "#{card.ref} is missing"
  end

  # It's fine for a card to be nowhere else while it's being played.
  def test_card_being_played_is_not_missing
    card = @game.hand(US).first
    @game.hands.remove(US, card)
    @game.current_cards << card

    @checks.after_move

    assert_empty @game.discards
  end

  def test_card_from_a_later_phase
    @game.discards << card("Fidel") << card("Wargames")
    @game.hands.remove(US, card("Fidel"))
    @game.hands.remove(USSR, card("Fidel"))
    @game.deck.instance_variable_get(:@cards).delete(card("Fidel"))

    assert_broken "Wargames should not be here"
  end

  def test_removed_card_comes_back
    card = take { |c| c.remove_after_event }

    @game.removed << card
    @checks.after_move

    @game.removed.delete(card)
    @game.discards << card

    assert_broken "#{card.ref} was removed, but came back"
  end

  def test_card_that_should_never_be_removed
    card = take { |c| !c.remove_after_event }
    @game.removed << card

    assert_broken "#{card.ref} should never be removed"
  end

  ## Limits

  def test_negative_influence
    cuba = @game.countries.find("Cuba")
    cuba.instance_variable_get(:@influence)[US] = -1

    assert_broken "Influence is negative in #{cuba}"
  end

  def test_defcon_out_of_range
    @game.defcon.instance_variable_set(:@value, 6)

    assert_broken "DEFCON is 6"
  end

  def test_military_ops_out_of_range
    @game.military_ops.instance_variable_get(:@ops)[US] = 6

    assert_broken "US has 6 military ops"
  end

  def test_turn_out_of_range
    @game.turn.start
    10.times { @game.turn.advance }

    # These would have joined the deck by now.
    @game.deck.add @game.cards.reject { |c| c.early? || c.china_card? }

    assert_broken "It is turn 11"
  end

  def test_space_race_goes_backwards
    @game.space_race.advance(US)
    @checks.after_move

    @game.space_race.instance_variable_get(:@positions)[US] = 0

    assert_broken "US is at 0 on the space race"
  end

  def test_too_many_space_race_attempts
    3.times { @game.space_race.attempt(USSR) }

    assert_broken "USSR has had too many space race attempts"
  end

  def test_game_carries_on_at_defcon_one
    @game.defcon.set(1)

    assert_broken "DEFCON is at 1, but the game isn't over"
  end

  def test_game_carries_on_at_twenty_vp
    @game.victory_track.award(USSR, 20)

    assert_broken "The score is -20, but the game isn't over"
  end

  def test_game_carries_on_after_the_end
    @game.victory.reason = "Final Scoring"

    assert_broken "The game is over, but is still waiting"
  end

  ## Leftovers

  def test_card_left_over_from_the_last_round
    @game.current_cards << card("Fidel")

    assert_broken "Fidel is still being played" do
      @checks.before_move Arbitrators::CardPlay.new(player: USSR)
    end
  end

  def test_wrong_player_has_a_round
    assert_broken "US is not the phasing player" do
      @checks.before_move Arbitrators::CardPlay.new(player: US)
    end
  end

  def test_event_left_over_from_the_last_turn
    @game.events_this_turn.add "Containment", US

    assert_broken "Containment should have ended with the turn" do
      start_turn
    end
  end

  def test_space_race_attempt_left_over_from_the_last_turn
    @game.space_race.attempt(US)

    assert_broken("US already has a space race attempt") { start_turn }
  end

  def test_military_ops_left_over_from_the_last_turn
    @game.military_ops.increment(US, 1)

    assert_broken("US already has military ops") { start_turn }
  end

  def test_hand_is_not_full
    @game.hands.remove(USSR, @game.hand(USSR).first)

    assert_broken("USSR should have 8 cards") { start_turn }
  end

  ## Rejected moves

  def test_rejected_move_changes_the_game
    before = @checks.snapshot

    @game.countries.find("Cuba").add_influence(US, 1)
    @game.defcon.set(4)

    assert_broken "A rejected move changed: influence, defcon" do
      @checks.after_rejected_move(before)
    end
  end

  def test_rejected_move_is_written_to_the_log
    before = @checks.snapshot

    @game.game_log.write "The US tried to play NATO."

    assert_broken "A rejected move changed: log" do
      @checks.after_rejected_move(before)
    end
  end

  def test_rejected_move_changes_what_the_game_is_waiting_for
    before = @checks.snapshot

    @game.engine.add_work_item Arbitrators::CardPlay.new(player: US)

    assert_broken "A rejected move changed: waiting_for, progress" do
      @checks.after_rejected_move(before)
    end
  end

  # Spends one point.
  def test_rejected_move_uses_up_operations
    counter = OpsCounter.new(4)

    @game.engine.add_work_item(
      Instructions::SnapshotCountries.new,
      Arbitrators::AddRestrictedInfluence.new(
        player: US, influence: US, ops_counter: counter
      )
    )

    @game.hint
    before = @checks.snapshot

    counter.accept([@game.countries.find("Canada")])

    assert_broken "A rejected move changed: progress" do
      @checks.after_rejected_move(before)
    end
  end

  ## The ending

  def test_reasons_that_do_not_agree_with_the_board
    [
      "20 Victory Points",
      "DEFCON set to 1 by USSR",
      "Coup attempted by USSR during Cuban Missile Crisis",
      "Control of Europe during scoring",
      "Wargames",
      "Final Scoring",
      "The dog ate it",
      nil
    ].each do |reason|
      assert_ending_broken US, reason
    end
  end

  def test_wrong_winner_at_defcon_one
    @game.defcon.set(1)

    assert_ending_broken USSR, "DEFCON set to 1 by USSR"
    assert_ending_agrees US,   "DEFCON set to 1 by USSR"
  end

  def test_wrong_winner_after_holding_a_scoring_card
    [US, USSR].each { |player| @game.hands.clear(player) }
    @game.hands.add(US, card("AsiaScoring"))

    assert_ending_broken US,   "Scoring card held"
    assert_ending_agrees USSR, "Scoring card held"
  end

  def assert_broken(message, &block)
    block ||= -> { @checks.after_move }

    error = assert_raises(GameChecks::Broken, message, &block)

    assert_equal message, error.message
  end

  # An instruction that the game didn't give its log to.
  def test_something_does_not_use_the_log_of_the_game
    @game.engine.instance_variable_get(:@history) << Instructions::Noop.new

    @game.defcon.set(1)
    end_game US, "DEFCON set to 1 by USSR"

    assert_broken "Instructions::Noop doesn't use the log of the game" do
      @checks.after_game(last_move)
    end
  end

  def assert_ending_broken(winner, reason)
    end_game winner, reason

    assert_raises(GameChecks::Broken, reason.inspect) do
      @checks.after_game(last_move)
    end
  end

  def assert_ending_agrees(winner, reason)
    end_game winner, reason
    @checks.after_game(last_move)

    assert_equal winner, @game.victory.winner
  end

  def end_game(winner, reason)
    @game.victory.winner = winner
    @game.victory.reason = reason
  end

  def last_move
    Move.new(player: USSR, instruction: Instructions::Noop.new)
  end

  def start_turn
    @game.turn.start
    @checks.before_move Arbitrators::HeadlineChoice.new(player: USSR)
  end

  def card(card_ref)
    @game.cards.find_by_ref(card_ref)
  end

  # Takes a matching card from one of the hands.
  def take(&block)
    player = [US, USSR].find { |p| @game.hand(p).any?(&block) }

    @game.hand(player).find(&block).tap do |card|
      @game.hands.remove(player, card)
    end
  end

end
