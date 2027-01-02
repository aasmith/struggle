require "helper"

# What a player can choose from. See the tests for possible instructions for what each
# arbitrator lists. Random games check that nothing is left out, see EveryInstruction.

class LegalMovesTest < Struggle::Test

  # DEFCON 4 protects Europe, and the USSR isn't in Haiti.
  def test_only_has_moves_that_would_be_accepted
    game = Game.new
    game.defcon.set(4)
    game.countries.find("Poland").add_influence(USSR, 1)
    game.countries.find("Cuba").add_influence(USSR, 1)

    game.engine.add_work_item Arbitrators::Coup.new(
      player: US, ops_counter: OpsCounter.new(2),
      country_names: %w(Poland Cuba Haiti)
    )

    assert_equal %w(Poland Cuba Haiti), countries(game.possible_moves)
    assert_equal %w(Cuba),              countries(game.legal_moves)
  end

  def test_looking_does_not_change_anything
    game = game_with_event("SouthAfricanUnrest")

    2.times do
      assert_equal ["South Africa", "Angola", "Botswana"],
        countries(game.legal_moves)
    end

    # The event adds this before the USSR gets to choose.
    assert_influence game, "South Africa", ussr: 1
  end

  # Finding out if there's anywhere left for influence means looking at every country. It
  # would be very slow to do that again for each of the moves.
  def test_does_not_start_again_for_every_move
    game = Game.new
    start_action_round game, US, holding: %w(Nato)
    game.countries.find("Italy").add_influence(US, 1)

    assert_move_accepted game, US, play_card(US, "Nato", INFLUENCE)

    times = 0

    game.hint.define_singleton_method(:complete?) do
      times += 1
      super()
    end

    assert_operator game.legal_moves.size, :>, 5
    assert_operator times, :<, 5
  end

  # Olympic Games doesn't say who is choosing.
  def test_moves_are_ready_to_be_made
    game = game_with_event("OlympicGames")
    move = game.legal_moves.last

    assert_equal US, move.player
    assert_equal US, move.instruction.player

    game.accept move

    assert move.executed?
  end

  def test_no_moves_when_the_game_is_over
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)

    refute_empty game.legal_moves

    game.engine.halt

    assert_empty game.legal_moves
    assert_empty game.possible_moves

    pass = Move.new(player: US, instruction: Instructions::Noop.new)

    refute game.engine.accepts?(pass)
  end

  ## Moves that an event allows at any time

  def test_missiles_can_be_removed_during_the_crisis
    game = crisis_for US

    assert_empty missile_moves(game)

    game.countries.find("Turkey").add_influence(US, 2)

    # Two are needed.
    game.countries.find("West Germany").add_influence(US, 1)

    assert_equal %w(Turkey), countries(missile_moves(game))

    # The US can still play a card instead.
    assert_includes game.legal_moves.map { |move| move.instruction.class },
      Instructions::PlayCard

    game.accept missile_moves(game).first

    assert_empty game.possible_moves.select { |move| missiles?(move) }
  end

  def test_ussr_can_only_remove_missiles_from_cuba
    game = crisis_for USSR

    ["Cuba", "Turkey", "West Germany"].each do |name|
      game.countries.find(name).add_influence(USSR, 2)
    end

    assert_equal %w(Cuba), countries(missile_moves(game))
  end

  # The crisis is for the US, so the USSR has nothing to remove.
  def test_missiles_are_only_offered_to_the_player_in_the_crisis
    game = crisis_for US, playing: USSR
    game.countries.find("Cuba").add_influence(USSR, 2)

    assert_empty game.possible_moves.select { |move| missiles?(move) }
  end

  # Starts an action round for one player, when the other has played the event.
  def crisis_for(player, playing: player)
    game = Game.new
    put_in_effect game, "CubanMissileCrisis", by: player.opponent
    start_action_round game, playing, holding: %w(Fidel)
    game
  end

  def missile_moves(game)
    game.legal_moves.select { |move| missiles?(move) }
  end

  def missiles?(move)
    Events::CardEvents::CubanMissileCrisis::RemoveMissiles === move.instruction
  end

  def countries(moves)
    moves.map { |move| move.instruction.country_name }
  end

end
