require "helper"

# Influence can only be placed in, or next to, countries where the player had
# influence at the start of the action round. See Ruling #4 (The Iron Lady).

class InstructionTests::PlayerActionRoundTest < Struggle::Test

  def setup
    @game = Game.new

    @game.engine.add_work_item(
      Instructions::PlayerActionRound.new(player: USSR)
    )
  end

  def test_influence_added_by_event_does_not_give_access
    play_event_then_influence "TheIronLady"

    assert_equal 1, @game.countries.find("Argentina").influence(USSR)

    assert_move_rejected @game, USSR, add_influence("Argentina")
    assert_move_rejected @game, USSR, add_influence("Chile")

    # Next to the USSR
    assert_move_accepted @game, USSR, add_influence("Poland")
  end

  def test_influence_removed_by_event_still_gives_access
    @game.countries.find("Egypt").add_influence(USSR, 1)

    play_event_then_influence "SadatExpelsSoviets"

    assert_equal 0, @game.countries.find("Egypt").influence(USSR)

    assert_move_accepted @game, USSR, add_influence("Egypt")
  end

  def test_snapshot_is_cleared_when_the_round_ends
    @game.hint

    assert @game.original_countries.countries

    # Has no cards to play
    assert_move_accepted @game, USSR, Instructions::Noop.new

    assert_nil @game.hint
    assert_nil @game.original_countries.countries
  end

  def play_event_then_influence(card_ref)
    @game.hands.add(USSR, @game.cards.find_by_ref(card_ref))

    [EVENT, INFLUENCE].each do |card_action|
      assert_move_accepted @game, USSR, Instructions::PlayCard.new(
        player: USSR, card_ref: card_ref, card_action: card_action
      )
    end
  end

  def add_influence(country_name)
    Instructions::AddInfluence.new(
      influence: USSR, amount: 1, country_name: country_name
    )
  end

end
