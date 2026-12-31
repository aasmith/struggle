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
    put_in_effect @game, "Containment", by: US

    play US, "DuckAndCover", INFLUENCE

    4.times { assert_move_accepted @game, US, add_influence(US, "Canada") }

    assert_nil @game.hint, "Should be worth 4 ops"
  end

  def test_coup_is_modified
    put_in_effect @game, "RedScarePurge", by: US
    @game.countries.find("Iran").add_influence(US, 1)

    play USSR, "Comecon", COUP

    assert_move_accepted @game, USSR, Instructions::Coup.new(
      player: USSR, country_name: "Iran"
    )

    assert_equal 2, @game.military_ops.value(USSR)
  end

  # Worth 2 ops, which is only just enough for the first space.
  def test_space_race_is_modified
    put_in_effect @game, "RedScarePurge", by: US

    @game.hands.add(USSR, @game.cards.find_by_ref("Fidel"))
    @game.engine.add_work_item Arbitrators::CardPlay.new(player: USSR)

    assert_move_rejected @game, USSR, play_card(USSR, "Fidel", SPACE)

    @game.events_this_turn.clear

    assert_move_accepted @game, USSR, play_card(USSR, "Fidel", SPACE)
  end

  def test_opponent_is_not_affected
    put_in_effect @game, "Containment",   by: US
    put_in_effect @game, "RedScarePurge", by: USSR

    play USSR, "Comecon", INFLUENCE

    3.times { assert_move_accepted @game, USSR, add_influence(USSR, "Finland") }

    assert_nil @game.hint, "Should be worth 3 ops"
  end

  def test_region_bonus_needs_every_point_to_be_in_the_region
    put_in_effect @game, "VietnamRevolts", by: USSR

    play USSR, "Comecon", INFLUENCE

    4.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }

    assert_nil @game.hint, "Should be worth 4 ops in Southeast Asia"

    play USSR, "Comecon", INFLUENCE

    2.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }
    assert_move_accepted @game, USSR, add_influence(USSR, "Finland")

    assert_nil @game.hint, "Should only be worth 3 ops elsewhere"
  end

  # References have to be exact. The game should still be waiting afterwards.
  def test_card_that_does_not_exist_is_rejected
    @game.hands.add(USSR, @game.cards.find_by_ref("Fidel"))
    @game.engine.add_work_item Arbitrators::CardPlay.new(player: USSR)

    ["fidel", "Nonsense", nil].each do |card_ref|
      assert_move_rejected @game, USSR, play_card(USSR, card_ref, EVENT)
    end

    assert_move_accepted @game, USSR, play_card(USSR, "Fidel", EVENT)
  end

  # The China Card is worth 5 in Asia, and 4 elsewhere.
  def test_region_bonus_counts_for_a_coup
    { "Pakistan" => 5, "Angola" => 4 }.each do |country_name, value|
      @game = Game.new(die: OneSidedDie.new(1))
      @game.countries.find(country_name).add_influence(US, 1)

      play USSR, "TheChinaCard", COUP

      assert_move_accepted @game, USSR, Instructions::Coup.new(
        player: USSR, country_name: country_name
      )

      assert_equal value, @game.military_ops.value(USSR), country_name
    end
  end

  def test_player_can_only_place_their_own_influence
    play USSR, "Comecon", INFLUENCE

    assert_move_rejected @game, USSR, add_influence(US,   "Finland")
    assert_move_rejected @game, US,   add_influence(USSR, "Finland")
    assert_move_rejected @game, US,   add_influence(US,   "Canada")
    assert_move_rejected @game, USSR, remove_influence(USSR, "Finland")
    assert_move_accepted @game, USSR, add_influence(USSR, "Finland")
  end

  # The player doesn't always get to choose whether the event happens. It could be
  # their opponent's card, or their headline.

  def test_prevented_event_does_nothing_and_the_card_is_discarded
    play USSR, "Nato", EVENT

    assert_nil @game.hint

    refute_includes @game.events_in_effect, "Nato"
    assert_equal %w(Nato), @game.discards.map(&:ref)
    assert_empty @game.removed
  end

  # The USSR would otherwise get to remove US influence.
  def test_event_prevented_by_another_does_nothing
    add_us_influence "Italy"
    put_in_effect @game, "TheIronLady", by: US

    play US, "SocialistGovernments", EVENT

    assert_nil @game.hint
    assert_equal %w(SocialistGovernments), @game.discards.map(&:ref)
  end

  # The player has to use every point, unless there is nothing left that they can do.
  # See Ruling #14.

  def test_cannot_stop_placing_influence_early
    play USSR, "Comecon", INFLUENCE

    3.times do
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, add_influence(USSR, "Finland")
    end

    assert_nil @game.hint
  end

  def test_cannot_stop_realigning_early
    add_us_influence "Italy"
    play USSR, "Comecon", REALIGNMENT

    3.times do
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, realign("Italy")
    end

    assert_nil @game.hint
  end

  # The card is worth one more, once all of its own points are used in the region.
  def test_cannot_stop_before_using_the_region_bonus
    play_with_vietnam_revolts "Comecon", INFLUENCE

    3.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }

    assert_move_rejected @game, USSR, Instructions::Noop.new
    assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam")

    assert_nil @game.hint
  end

  def test_region_bonus_cannot_be_used_to_realign_elsewhere
    add_us_influence "Thailand", "Italy"
    play_with_vietnam_revolts "Comecon", REALIGNMENT

    3.times { assert_move_accepted @game, USSR, realign("Thailand") }

    assert_move_rejected @game, USSR, realign("Italy")
    assert_move_accepted @game, USSR, realign("Thailand")

    assert_nil @game.hint
  end

  # There is a point left after paying double twice with a 4 op card.
  def test_play_ends_when_the_region_bonus_is_not_enough_for_influence
    add_us_influence "Vietnam", "Thailand", "Laos/Cambodia"
    play_with_vietnam_revolts "NuclearTestBan", INFLUENCE

    2.times { assert_move_accepted @game, USSR, add_influence(USSR, "Vietnam") }

    assert_nil @game.hint
  end

  def test_play_ends_when_there_is_nowhere_in_the_region_to_realign
    add_us_influence "Thailand", "Italy"
    play_with_vietnam_revolts "Comecon", REALIGNMENT

    3.times { assert_move_accepted @game, USSR, realign("Thailand") }

    thailand = @game.countries.find("Thailand")
    thailand.remove_influence(US, thailand.influence(US))

    assert_nil @game.hint
  end

  def play_with_vietnam_revolts(card_ref, card_action)
    put_in_effect @game, "VietnamRevolts", by: USSR

    play USSR, card_ref, card_action
  end

  def add_us_influence(*country_names)
    country_names.each do |country_name|
      @game.countries.find(country_name).add_influence(US, 10)
    end
  end

  def realign(country_name)
    Instructions::Realignment.new(player: USSR, country_name: country_name)
  end

  def play(player, card_ref, card_action)
    @game.engine.add_work_item(
      Instructions::SnapshotCountries.new,
      play_card(player, card_ref, card_action)
    )
  end

end
