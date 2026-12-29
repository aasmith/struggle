require "helper"

# A player can qualify for an eighth action round in two ways. Either they are
# the only one to have reached Space Station, the last space of the space race,
# or they are the US and North Sea Oil was played this turn.

class InstructionTests::OptionalActionRoundTest < Struggle::Test

  def setup
    @game = Game.new

    @game.engine.add_work_item(
      Instructions::OptionalActionRound.new(player: USSR),
      Instructions::OptionalActionRound.new(player: US)
    )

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

  def test_only_the_us_gets_a_round_from_north_sea_oil
    @game.events_this_turn.add "NorthSeaOil", US

    assert_move_accepted @game, US, Instructions::Noop.new
    assert_nil @game.hint
  end

  def test_qualifying_twice_is_still_only_one_round
    reach_space_station US
    @game.events_this_turn.add "NorthSeaOil", US

    assert_move_accepted @game, US, Instructions::Noop.new
    assert_nil @game.hint
  end

  def test_ussr_plays_first_when_both_qualify
    reach_space_station USSR
    @game.events_this_turn.add "NorthSeaOil", US

    assert_move_accepted @game, USSR, Instructions::Noop.new
    assert_move_accepted @game, US,   Instructions::Noop.new
    assert_nil @game.hint
  end

  # The US doesn't qualify until the USSR has played its own extra round.
  def test_ussr_can_play_north_sea_oil_in_its_extra_round
    reach_space_station USSR
    hold USSR, "NorthSeaOil"

    assert_move_accepted @game, USSR, play("NorthSeaOil", USSR)
    assert_move_accepted @game, USSR, play("NorthSeaOil", USSR, INFLUENCE)

    3.times do
      assert_move_accepted @game, USSR, add_influence(USSR, "Finland")
    end

    assert_move_accepted @game, US, Instructions::Noop.new
    assert_nil @game.hint
  end

  def reach_space_station(player)
    8.times { @game.space_race.advance(player) }
  end

  def hold(player, card_ref)
    @game.hands.add(player, @game.cards.find_by_ref(card_ref))
  end

  def play(card_ref, player, card_action = EVENT)
    Instructions::PlayCard.new(
      player: player, card_ref: card_ref, card_action: card_action
    )
  end

end
