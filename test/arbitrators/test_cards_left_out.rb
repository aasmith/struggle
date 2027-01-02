require "helper"

# Why a player can't choose one of their own cards, in a few words. They can see all of
# their hand while they choose, so they might wonder.

class CardsLeftOutTest < Struggle::Test

  def setup
    @game = Game.new
  end

  # UN Intervention needs another card, and The China Card doesn't have an event.
  def test_headline
    give_cards @game, USSR, "UnIntervention", "Fidel"
    ask Arbitrators::HeadlineChoice.new(player: USSR)

    assert_left_out "UnIntervention" => "not a headline", "TheChinaCard" => "not a headline"
  end

  def test_discarding_a_card
    give_cards @game, USSR, "AsiaScoring", "Fidel"
    ask Arbitrators::DiscardChoice.new(player: USSR)

    assert_left_out "TheChinaCard" => "can't be discarded"
  end

  def test_discarding_a_card_that_is_worth_enough
    give_cards @game, USSR, "AsiaScoring", "Fidel", "Comecon"

    ask Arbitrators::DiscardToPrevent.new(
      player: USSR, minimum_value: 3, prevents: EmptyInstruction.new,
      passing: "Don't discard"
    )

    assert_left_out(
      "AsiaScoring"  => "worth too little",
      "Fidel"        => "worth too little",
      "TheChinaCard" => "can't be discarded"
    )
  end

  ## Action rounds

  def test_opponents_card_has_to_be_finished
    start_action_round @game, USSR, holding: %w(DuckAndCover Comecon)

    assert_move_accepted @game, USSR, play_card(USSR, "DuckAndCover", EVENT)
    @game.hint

    assert_left_out(
      "Comecon"      => "Duck and Cover has to be finished first",
      "TheChinaCard" => "Duck and Cover has to be finished first"
    )
  end

  def test_china_card_that_is_face_down
    @game.china_card.use
    start_action_round @game, USSR, holding: %w(Fidel)
    @game.hint

    assert_left_out "TheChinaCard" => "face down until next turn"
  end

  def test_missile_envy
    start_action_round @game, USSR, holding: %w(MissileEnvy Comecon AsiaScoring)
    has_to_use_missile_envy USSR

    assert_left_out(
      "Comecon"      => "Missile Envy has to be used first",
      "AsiaScoring"  => "Missile Envy has to be used first",
      "TheChinaCard" => "Missile Envy has to be used first"
    )

    # The others don't have to wait for The China Card as well.
    @game.china_card.use

    assert_left_out(
      "Comecon"      => "Missile Envy has to be used first",
      "AsiaScoring"  => "Missile Envy has to be used first",
      "TheChinaCard" => "face down until next turn"
    )
  end

  def test_escaping_from_a_trap
    put_in_effect @game, "BearTrap", by: US
    start_action_round @game, USSR, holding: %w(Nasser AsiaScoring Fidel)

    assert_left_out(
      "Nasser"       => "worth too little",
      "AsiaScoring"  => "worth too little",
      "TheChinaCard" => "can't be discarded"
    )
  end

  # Comecon is worth enough, so that isn't why.
  def test_missile_envy_in_a_trap
    put_in_effect @game, "BearTrap", by: US
    start_action_round @game, USSR, holding: %w(MissileEnvy Comecon)
    has_to_use_missile_envy USSR

    assert_left_out(
      "Comecon"      => "Missile Envy has to be used first",
      "TheChinaCard" => "can't be discarded"
    )
  end

  ## Events

  def test_card_to_go_with_un_intervention
    start_action_round @game, USSR, holding: %w(UnIntervention DuckAndCover Fidel)

    assert_move_accepted @game, USSR, play_card(USSR, "UnIntervention", EVENT)
    @game.hint

    assert_left_out "Fidel" => "not a US event", "TheChinaCard" => "not a US event"
  end

  # Grain Sales to Soviets uses it for the card that was drawn.
  def test_un_intervention_for_a_certain_card
    give_cards @game, US, "Fidel", "Comecon", "Nato"

    ask Events::CardEvents::UnIntervention::OpponentCardPlay.new(
      player: US, card_ref: "Fidel"
    )

    assert_left_out "Comecon" => "only Fidel can be used", "Nato" => "not a USSR event"
  end

  def test_grain_sales_to_soviets
    give_cards @game, US, "Nato"
    give_cards @game, USSR, "DuckAndCover"
    play_event @game, "GrainSalesToSoviets"

    assert_left_out "Nato" => "only Duck and Cover can be used"

    # The drawn card can have the opponent's event, which has to be finished as well.
    @game = Game.new
    give_cards @game, US, "Nato"
    give_cards @game, USSR, "Fidel"
    play_event @game, "GrainSalesToSoviets"

    assert_move_accepted @game, US, play_card(US, "Fidel", EVENT)
    @game.hint

    assert_left_out "Nato" => "Fidel has to be finished first"
  end

  def test_giving_up_a_card_for_missile_envy
    give_cards @game, USSR, "Comecon", "WarsawPactFormed", "Fidel", "AsiaScoring"
    play_event @game, "MissileEnvy", player: US

    assert_left_out(
      "Fidel"        => "worth less than the others",
      "AsiaScoring"  => "worth less than the others",
      "TheChinaCard" => "can't be given up"
    )
  end

  def test_choosing_from_the_other_hand
    give_cards @game, USSR, "Comecon"
    give_cards @game, US,   "Nato"
    play_event @game, "AldrichAmesRemix"

    assert_left_out "Comecon" => "not in the US hand", "TheChinaCard" => "not in the US hand"
  end

  def test_choosing_from_the_discards
    give_cards @game, US, "Nato"
    @game.discards << @game.cards.find_by_ref("DuckAndCover")
    ask Arbitrators::ReclaimChoice.new(player: US)

    assert_left_out "Nato" => "not in the discards"

    @game = Game.new
    @game.space_race.advance US
    give_cards @game, US, "Nato"
    @game.discards << @game.cards.find_by_ref("DuckAndCover")
    play_event @game, "StarWars"

    assert_left_out "Nato" => "not in the discards"
  end

  # Nothing stops the player from using these, so there's not much to say. In particular, it
  # isn't because of an event that doesn't affect them.
  def test_any_other_reason
    { US => "Fidel", USSR => "MissileEnvy" }.each do |player, card_ref|
      @game = Game.new
      start_action_round @game, player, holding: [card_ref]
      has_to_use_missile_envy USSR

      card = @game.cards.find_by_ref(card_ref)

      assert_equal "not one of the choices", @game.hint.reason_to_leave_out(card)
    end
  end

  ## Helpers

  def ask(arbitrator)
    @game.engine.add_work_item arbitrator
  end

  def has_to_use_missile_envy(player)
    @game.events_in_effect.add(
      "MissileEnvy",
      Events::CardEvents::MissileEnvy::Obligation.new(
        player, @game.hands, @game.rounds_left
      )
    )
  end

  # Checks that these are all of the cards that the player can't choose, and why.
  def assert_left_out(expected)
    @game.action_round.start
    @game.action_round.total = 6

    player = @game.hint.player

    chosen = @game.legal_moves.map(&:instruction).
      select { |instruction| instruction.respond_to?(:card_ref) }.map(&:card_ref)

    held = @game.hand(player).to_a
    held += @game.cards.select(&:china_card?) if @game.china_card.holder == player

    left_out = held.reject { |card| chosen.include?(card.ref) }

    assert_equal expected,
      left_out.to_h { |card| [card.ref, @game.hint.reason_to_leave_out(card)] }
  end

end
