require "helper"

class ArbitratorTests::CardPlayTest < Struggle::Test

  def setup
    # A two-part move sequence: USSR playing US card
    @event_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "Defectors",
        card_action: :event
      )
    )

    @ops_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "Defectors",
        card_action: :influence
      )
    )

    # A regular one-part move: USSR playing USSR card
    @single_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "SocialistGovernments",
        card_action: :influence
      )
    )

    # Playing the china card for influence.
    @china_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "TheChinaCard",
        card_action: :influence
      )
    )

    # Playing the china card for event.
    @china_event = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "TheChinaCard",
        card_action: :event
      )
    )

    # Spacing an opponent event card
    @space_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "Defectors",
        card_action: :space
      )
    )

    # Playing a card the player doesn't have
    @bad_card_move = EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "SuezCrisis",
        card_action: :event
      )
    )

    # Player acknowledging that they are unable to play.
    @noop = EmptyMove.new(
      player: USSR,
      instruction: Instructions::Noop.new
    )

    cards = TEST_CARDS

    [@event_move, @ops_move, @single_move, @china_move, @china_event,
     @space_move, @bad_card_move].each do |m|
      Game.new.injector.inject(m.instruction)

      m.instruction.cards = cards
    end

    @arb = Arbitrators::CardPlay.new(player: USSR)

    @arb.cards = cards
    @arb.hands = Hands.new
    @arb.china_card = ChinaCard.new
    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
    @arb.events_in_effect = EventsInEffect.new
    @arb.prevented_events = PreventedEvents.new(cards, @arb.events_in_effect)

    # Give the USSR two cards
    @arb.hands.add(USSR, @arb.cards.find_by_ref("SocialistGovernments"))
    @arb.hands.add(USSR, @arb.cards.find_by_ref("Defectors"))

    # Give the US a card
    @arb.hands.add(US, @arb.cards.find_by_ref("SuezCrisis"))
  end

  def test_single_play
    assert @arb.accepts?(@single_move), "Should accept player's own card"

    @arb.accept @single_move

    assert @arb.complete?, "Arb should be complete after playing own card"
  end

  def test_two_part_play_event_then_ops
    assert @arb.accepts?(@event_move), "Should accept opponent card for event"
    @arb.accept @event_move

    refute @arb.complete?,
      "Arb should be incomplete after one move when playing an opponent card"

    assert @arb.accepts?(@ops_move), "Should accept opponent card for ops"
    @arb.accept @ops_move

    assert @arb.complete?,
      "Arb should be complete after two moves when playing opponent card"
  end

  def test_two_part_play_ops_then_event
    assert @arb.accepts?(@ops_move), "Should accept opponent card for ops"
    @arb.accept @ops_move

    refute @arb.complete?,
      "Arb should be incomplete after one move when playing an opponent card"

    assert @arb.accepts?(@event_move), "Should accept opponent card for event"
    @arb.accept @event_move

    assert @arb.complete?,
      "Arb should be complete after two moves when playing opponent card"
  end

  def test_two_part_play_doesnt_accept_two_events
    @arb.accept @event_move

    refute @arb.accepts?(@event_move), "Should not accept another event"
  end

  def test_two_part_play_doesnt_accept_two_operations
    @arb.accept @ops_move

    %i(space coup realignment influence).each do |card_action|
      another_ops_move = EmptyMove.new(
        player: USSR,
        instruction: Instructions::PlayCard.new(
          player: USSR,
          card_ref: "Defectors",
          card_action: card_action
        )
      )

      refute @arb.accepts?(another_ops_move),
        "Should not accept another operation"
    end
  end

  def test_two_part_play_only_accepts_same_card_for_each_step
    assert @arb.accepts?(@event_move), "Should accept opponent card for event"
    @arb.accept(@event_move)

    # card will be removed from hand by some instruction...
    @arb.hands.remove(USSR, "Defectors")

    # The USSR is holding this one too, and could have played it to begin with.
    refute @arb.accepts?(@single_move), "Should not accept a different card"

    assert @arb.accepts?(@ops_move), "Should accept opponent card for ops"
    @arb.accept(@ops_move)
  end

  def test_play_of_china_card_with_possession
    assert @arb.accepts?(@china_move), "Should accept china card"

    @arb.accept @china_move

    assert @arb.complete?, "Arb should be complete after playing china card"
  end

  def test_china_card_cannot_be_played_when_face_down
    @arb.china_card.playable = false
    refute @arb.accepts?(@china_move), "Should reject unplayable china card"
  end

  def test_china_card_cannot_be_played_when_held_by_opponent
    @arb.china_card.holder = US
    refute @arb.accepts?(@china_move), "Should reject opponent-held china card"
  end

  def test_china_card_cannot_be_played_for_event
    refute @arb.accepts?(@china_event), "Should reject china card for event"
  end

  # The instruction can't be created like this, but could be changed afterwards.
  def test_card_cannot_be_played_for_something_that_does_not_exist
    [:nap, "event", nil].each do |card_action|
      @single_move.instruction.card_action = card_action

      refute @arb.accepts?(@single_move), "Should reject #{card_action.inspect}"
    end
  end

  def test_scoring_card_can_only_be_played_for_event
    @arb.hands.add(USSR, @arb.cards.find_by_ref("AsiaScoring"))

    OPERATIONS.each do |operation|
      refute @arb.accepts?(scoring_move(operation)),
        "Should reject scoring card for #{operation}"
    end

    assert @arb.accepts?(scoring_move(EVENT)),
      "Should accept scoring card for event"
  end

  def scoring_move(card_action)
    EmptyMove.new(
      player: USSR,
      instruction: Instructions::PlayCard.new(
        player: USSR,
        card_ref: "AsiaScoring",
        card_action: card_action
      )
    )
  end

  def test_spacing_opponent_card_is_a_single_play
    assert @arb.accepts?(@space_move), "Should accept card for space"

    @arb.accept @space_move

    assert @arb.complete?, "Arb should be complete after spacing a card"
  end

  def test_opponent_card_cannot_be_spaced_after_its_event
    @arb.accept @event_move

    refute @arb.accepts?(@space_move), "Should reject spacing after the event"

    assert @arb.accepts?(@ops_move), "Should still accept other operations"
  end

  def test_space_denied_when_guarded
    @arb.guard_resolver = FixedGuardResolver.new(DisagreeableGuard.new)
    refute @arb.accepts? @space_move

    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
    assert @arb.accepts? @space_move
  end

  def test_influence_denied_when_guarded
    @arb.guard_resolver = FixedGuardResolver.new(DisagreeableGuard.new)
    refute @arb.accepts? @ops_move

    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
    assert @arb.accepts? @ops_move
  end

  def test_coup_denied_when_guarded
    @ops_move.instruction.card_action = :coup

    @arb.guard_resolver = FixedGuardResolver.new(DisagreeableGuard.new)
    refute @arb.accepts? @ops_move

    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
    assert @arb.accepts? @ops_move
  end

  def test_realignment_denied_when_guarded
    @ops_move.instruction.card_action = :realignment

    @arb.guard_resolver = FixedGuardResolver.new(DisagreeableGuard.new)
    refute @arb.accepts? @ops_move

    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
    assert @arb.accepts? @ops_move
  end

  def test_card_cannot_be_played_if_not_held
    refute @arb.accepts?(@bad_card_move), "Should reject a card not in hand"
  end

  def test_card_play_cannot_be_skipped_if_cards_in_hand
    refute @arb.accepts?(@noop), "Cannot arbitrarily skip playing of a card"
  end

  def test_card_play_can_be_skipped_if_no_cards_in_hand
    # No more cards left...
    @arb.hands.clear(USSR)

    # USSR still has the china card, but playing of the china card can never
    # be compelled.

    assert @arb.accepts?(@noop), "Can skip card play when hand is empty"

    @arb.accept(@noop)

    assert @arb.complete?, "Arb should be complete after skipping play"
  end

  def test_china_card_can_be_played_if_no_cards_in_hand
    @arb.hands.clear(USSR)

    assert @arb.accepts?(@china_move), "Can still choose to play china card"

    @arb.china_card.playable = false

    refute @arb.accepts?(@china_move), "Should reject unplayable china card"
    assert @arb.accepts?(@noop)
  end

  def test_playing_last_card_in_hand_in_two_parts_denies_noop
    # When playing as two parts, the card is removed from the hand on the
    # first part. This leaves open the possibility that the player may
    # try to play a noop on the second part, as the arb might naively check
    # the hand. When it sees it is empty, it could incorrectly allow a noop.

    # Reduce hand to one card.
    @arb.hands.clear(USSR)
    @arb.hands.add(USSR, "Defectors")

    # Play first part.
    @arb.accept @event_move

    # Remove the card from hand.
    @arb.hands.clear(USSR)

    refute @arb.accepts?(@noop), "Noop must be rejected playing second part"
  end

  def test_optional_play_allows_normal_play
    @arb.optional = true

    assert @arb.accepts?(@single_move)
  end

  def test_optional_play_allows_player_to_pass
    @arb.optional = true

    assert @arb.accepts?(@noop), "Must allow player to skip optional plays"
  end

  def test_optional_play_cannot_be_skipped_half_way_through
    @arb.optional = true

    @arb.accept @event_move

    refute @arb.accepts?(@noop), "Must still play the card for operations"
  end

end
