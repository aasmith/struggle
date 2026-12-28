require "helper"

# The only player to have reached Space Station, the last space of the space
# race, can play an eighth action round.

class InstructionTests::OptionalActionRoundTest < Struggle::Test

  def setup
    @game = Game.new
    @game.action_round.start
    @game.engine.add_work_item Instructions::OptionalActionRound.new(number: 8)

    hold US,   "DuckAndCover"
    hold USSR, "Fidel"
  end

  def test_only_the_player_with_the_bonus_can_play_a_card
    reach_space_station USSR

    assert_move_rejected @game, US, play("DuckAndCover", US)
    assert_move_accepted @game, USSR, play("Fidel", USSR)

    assert_influence @game, "Cuba", ussr: 3
    assert_nil @game.hint, "The US should not have a round"
  end

  def test_player_can_pass
    reach_space_station US

    assert_move_accepted @game, US, Instructions::Noop.new

    assert_equal %w(DuckAndCover), @game.hand(US).map(&:ref)
    assert_nil @game.hint
  end

  def test_no_round_without_the_bonus
    7.times { @game.space_race.advance(US) }

    assert_nil @game.hint
  end

  def test_no_round_once_both_have_reached_the_space
    reach_space_station US
    reach_space_station USSR

    assert_nil @game.hint
  end

  def reach_space_station(player)
    8.times { @game.space_race.advance(player) }
  end

  def hold(player, card_ref)
    @game.hands.add(player, @game.cards.find_by_ref(card_ref))
  end

  def play(card_ref, player)
    Instructions::PlayCard.new(
      player: player, card_ref: card_ref, card_action: EVENT
    )
  end

end
