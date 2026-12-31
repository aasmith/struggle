require "helper"

# A rejected move can say why, but only to whoever made it. The reason could name a card
# in their hand.

class RejectedMovesTest < Struggle::Test

  def test_event_that_needs_another_first
    game = Game.new
    start_action_round game, US, holding: %w(Nato)

    assert_rejected_because(
      "NATO needs the event of Marshall Plan or Warsaw Pact Formed first.",
      game, US, play_card(US, "Nato", EVENT)
    )
  end

  def test_event_that_is_prevented
    game = Game.new
    put_in_effect game, "CampDavidAccords", by: US
    start_action_round game, USSR, holding: %w(ArabIsraeliWar)

    assert_rejected_because(
      "The event of Arab-Israeli War is prevented by Camp David Accords.",
      game, USSR, play_card(USSR, "ArabIsraeliWar", EVENT)
    )
  end

  def test_event_chosen_by_star_wars
    game = game_with_event("StarWars")
    game.space_race.advance(US)

    %w(Nato Fidel).each do |card_ref|
      game.discards << game.cards.find_by_ref(card_ref)
    end

    assert_rejected_because(
      "NATO needs the event of Marshall Plan or Warsaw Pact Formed first.",
      game, US, play_card(US, "Nato", EVENT)
    )

    # These have nothing to do with the event.
    assert_rejected_because nil, game, US, play_card(US, "Solidarity", EVENT)
    assert_rejected_because nil, game, US, play_card(US, "Nato", INFLUENCE)
    assert_rejected_because nil, game, USSR, play_card(USSR, "Nato", EVENT)
  end

  def test_country_that_does_not_exist
    game = Game.new
    start_action_round game, USSR, holding: %w(Comecon)

    assert_move_accepted game, USSR, play_card(USSR, "Comecon", INFLUENCE)

    assert_rejected_because(
      'No country found for "Atlantis"',
      game, USSR, add_influence(USSR, "Atlantis")
    )
  end

  def test_card_that_does_not_exist
    game = Game.new
    start_action_round game, US, holding: %w(Nato)

    assert_rejected_because(
      'No card found with reference "Atlantis"',
      game, US, play_card(US, "Atlantis", EVENT)
    )
  end

  # Only gives a reason when it's the real one.
  def test_no_reason_when_it_is_something_else
    game = Game.new
    start_action_round game, US, holding: %w(Nato)

    assert_rejected_because nil, game, USSR, play_card(USSR, "Nato", EVENT)
    assert_rejected_because nil, game, US,   play_card(US, "Solidarity", EVENT)
    assert_rejected_because nil, game, US,   Instructions::Noop.new
  end

  # The US has to discard a card, no matter which events have happened.
  def test_no_reason_when_trapped
    game = Game.new
    put_in_effect game, "Quagmire", by: USSR
    start_action_round game, US, holding: %w(Nato)

    assert_rejected_because nil, game, US, play_card(US, "Nato", EVENT)
  end

  def test_reason_is_forgotten_if_the_same_move_is_accepted_later
    game = Game.new
    start_action_round game, US, holding: %w(Nato)

    move = Move.new(player: US, instruction: play_card(US, "Nato", EVENT))

    game.accept move
    assert move.rejected_because

    game.events_in_effect.add "MarshallPlan"

    game.accept move
    assert move.executed?
    assert_nil move.rejected_because
  end

  def assert_rejected_because(reason, game, player, instruction)
    move = Move.new(player: player, instruction: instruction)

    game.accept move

    refute move.executed?

    if reason
      assert_equal reason, move.rejected_because
    else
      assert_nil move.rejected_because
    end
  end

end
