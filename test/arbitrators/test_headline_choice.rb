require "helper"

class ArbitratorTests::HeadlineChoiceTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_chosen_card_leaves_the_hand
    hold USSR, "Fidel", "DuckAndCover"
    wait_for_choice USSR

    assert_move_accepted @game, USSR, choose(USSR, "Fidel")

    assert_equal ["DuckAndCover"], @game.hand(USSR).map(&:ref)
    assert_equal "Fidel", @game.headlines.get(USSR).ref

    assert_nil @game.hint, "Should not be waiting for anything else"
  end

  # Unlike an action round, there are no operations to follow the event.
  def test_opponent_card_takes_a_single_move
    hold USSR, "DuckAndCover"
    wait_for_choice USSR

    assert_move_accepted @game, USSR, choose(USSR, "DuckAndCover")

    assert_nil @game.hint, "Should not be waiting for anything else"
  end

  def test_scoring_card_can_be_chosen
    hold US, "AsiaScoring"
    wait_for_choice US

    assert_move_accepted @game, US, choose(US, "AsiaScoring")
  end

  # The other headline could allow the event before it happens.
  def test_prevented_event_can_be_chosen
    hold US, "Nato"
    wait_for_choice US

    @game.engine.add_work_item Instructions::PreventPlayOfEvent.new(
      card_ref: "Nato", reason: "Marshall Plan has not been played."
    )

    assert_move_accepted @game, US, choose(US, "Nato")
  end

  def test_un_intervention_cannot_be_chosen
    hold USSR, "UnIntervention"
    wait_for_choice USSR

    assert_move_rejected @game, USSR, choose(USSR, "UnIntervention")
  end

  def test_china_card_cannot_be_chosen
    hold USSR, "Fidel"
    wait_for_choice USSR

    assert @game.china_card.playable_by?(USSR)
    assert_move_rejected @game, USSR, choose(USSR, "TheChinaCard")
  end

  def test_card_must_be_in_own_hand
    hold USSR, "Fidel"
    hold US,   "DuckAndCover"
    wait_for_choice USSR

    assert_move_rejected @game, USSR, choose(USSR, "DuckAndCover")
  end

  def test_card_that_does_not_exist_is_rejected
    hold USSR, "Fidel"
    wait_for_choice USSR

    assert_move_rejected @game, USSR, choose(USSR, "fidel")
    assert_move_accepted @game, USSR, choose(USSR, "Fidel")
  end

  def test_opponent_cannot_choose
    hold USSR, "Fidel"
    hold US,   "DuckAndCover"
    wait_for_choice USSR

    assert_move_rejected @game, US, choose(US, "DuckAndCover")
    assert_move_rejected @game, US, choose(USSR, "Fidel")
  end

  def test_player_cannot_pass
    hold USSR, "Fidel"
    wait_for_choice USSR

    assert_move_rejected @game, USSR, Instructions::Noop.new
  end

  # A rejected move is written to the log, where the opponent can see it.
  def test_move_does_not_name_the_card
    move = Move.new(player: USSR, instruction: choose(USSR, "Fidel"))

    assert_includes move.to_s, "USSR"
    refute_includes move.to_s, "Fidel"
  end

  def test_headlines_only_say_who_has_chosen
    hold USSR, "Fidel"
    wait_for_choice USSR

    assert_move_accepted @game, USSR, choose(USSR, "Fidel")

    assert_equal "<Headlines: US: none, USSR: chosen>", @game.headlines.inspect
  end

  def hold(player, *card_refs)
    card_refs.each do |card_ref|
      @game.hands.add(player, @game.cards.find_by_ref(card_ref))
    end
  end

  def wait_for_choice(player)
    @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: player)
  end

  def choose(player, card_ref)
    Instructions::ChooseHeadline.new(player: player, card_ref: card_ref)
  end

end
