require "helper"

# A player only has to say who they are once, when they make the move. In these tests,
# the instruction doesn't have a player. See Move for why they both can.

class MoveTest < Struggle::Test

  def test_playing_a_card
    [EVENT, INFLUENCE, COUP, REALIGNMENT, SPACE].each do |card_action|
      game = Game.new
      game.countries.find("Iran").add_influence(US, 1)

      start_action_round game, USSR, holding: %w(Comecon)

      assert_move_accepted game, USSR, play_card(nil, "Comecon", card_action)
      assert_empty game.hand(USSR)
    end
  end

  def test_discarding_a_card
    game = game_with_event("Blockade")
    give_cards game, US, "DuckAndCover"

    assert_move_accepted game, US, discard(nil, "DuckAndCover")

    assert_empty game.hand(US)
    assert_equal %w(DuckAndCover), game.discards.map(&:ref)
  end

  def test_taking_a_card_from_the_discards
    game = game_with_event("SaltNegotiations")
    game.phasing_player.player = US
    game.discards << game.cards.find_by_ref("Fidel")

    assert_move_accepted game, US, Instructions::ReclaimCard.new(
      player: nil, card_ref: "Fidel"
    )

    assert_equal %w(Fidel), game.hand(US).map(&:ref)
  end

  # The coup fails, but still counts.
  def test_attempting_a_coup
    game = Game.new(die: OneSidedDie.new(1))
    game.countries.find("Iran").add_influence(US, 1)

    start_action_round game, USSR, holding: %w(Fidel)

    assert_move_accepted game, USSR, play_card(USSR, "Fidel", COUP)

    assert_move_accepted game, USSR, Instructions::Coup.new(
      player: nil, country_name: "Iran"
    )

    assert_equal 4, game.defcon.value
    assert_equal 2, game.military_ops.value(USSR)
  end

  # The USSR has to say that it's the US who is discarding.
  def test_aldrich_ames_remix_needs_a_player
    game = game_with_event("AldrichAmesRemix")
    give_cards game, US, "Fidel"

    assert_move_rejected game, USSR, discard(nil, "Fidel")
    assert_move_accepted game, USSR, discard(US,  "Fidel")
  end

  def test_player_that_is_wrong_is_rejected
    game = game_with_event("Blockade")
    give_cards game, US, "DuckAndCover"

    [USSR, "US", :us].each do |player|
      assert_move_rejected game, US, discard(player, "DuckAndCover")
    end

    assert_move_rejected game, USSR, discard(nil, "DuckAndCover")
    assert_move_accepted game, US,   discard(US,  "DuckAndCover")
  end

  def test_player_that_is_wrong_is_rejected_for_a_free_move
    game = Game.new
    game.engine.add_work_item Arbitrators::FreeMove.new(player: US, ops: 4)

    [USSR, "US", :us].each do |player|
      %i(coup realignment influence).each do |operation|
        assert_move_rejected game, US, Instructions::FreeMove.new(
          player: player, operation: operation
        )
      end
    end
  end

end
