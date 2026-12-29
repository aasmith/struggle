require "helper"

# Events that modify operations apply to a card for all purposes. See 7.4.2, and
# Operation Points in DESIGN.md.

class InstructionTests::PlayCardTest < Struggle::Test

  def setup
    # Never rolls low enough to advance in the space race.
    @game = Game.new(die: OneSidedDie.new(6))
  end

  # Both of these cards are worth 3 ops.

  def test_influence_is_modified
    @game.events_this_turn.add "Containment", US

    play US, "DuckAndCover", INFLUENCE

    4.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

    assert_nil @game.hint, "Should be worth 4 ops"
  end

  def test_coup_is_modified
    @game.events_this_turn.add "RedScarePurge", USSR
    @game.countries.find("Iran").add_influence(US, 1)

    play USSR, "Comecon", COUP

    assert_move_accepted @game, USSR, Instructions::Coup.new(
      player: USSR, country_name: "Iran"
    )

    assert_equal 2, @game.military_ops.value(USSR)
  end

  # Worth 2 ops, which is only just enough for the first space.
  def test_space_race_is_modified
    @game.events_this_turn.add "RedScarePurge", USSR

    @game.hands.add(USSR, @game.cards.find_by_ref("Fidel"))
    @game.engine.add_work_item Arbitrators::CardPlay.new(player: USSR)

    assert_move_rejected @game, USSR, play_card(USSR, "Fidel", SPACE)

    @game.events_this_turn.clear

    assert_move_accepted @game, USSR, play_card(USSR, "Fidel", SPACE)
  end

  def test_opponent_is_not_affected
    @game.events_this_turn.add "Containment", US
    @game.events_this_turn.add "RedScarePurge", US

    play USSR, "Comecon", INFLUENCE

    3.times { assert_move_accepted @game, USSR, add_influence(USSR, "Finland") }

    assert_nil @game.hint, "Should be worth 3 ops"
  end

  def test_region_bonus_needs_every_point_to_be_in_the_region
    @game.events_this_turn.add "VietnamRevolts", USSR
    @game.countries.find("Vietnam").add_influence(USSR, 1)

    play USSR, "Comecon", INFLUENCE

    4.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }

    assert_nil @game.hint, "Should be worth 4 ops in Southeast Asia"

    play USSR, "Comecon", INFLUENCE

    2.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }
    assert_move_accepted @game, USSR, add_influence(USSR, "Finland")

    assert_nil @game.hint, "Should only be worth 3 ops elsewhere"
  end

  def play(player, card_ref, card_action)
    @game.engine.add_work_item play_card(player, card_ref, card_action)
  end

  def play_card(player, card_ref, card_action)
    Instructions::PlayCard.new(
      player: player, card_ref: card_ref, card_action: card_action
    )
  end

end
