require "helper"

# The course of a whole game, from the setup to final scoring.

class InstructionTests::GameTest < Struggle::Test

  def setup
    @game = Game.new
    @game.start
  end

  def test_players_see_their_cards_before_placing_influence
    assert_equal USSR, @game.hint.player
    assert_equal [8, 8], hand_sizes
  end

  def test_ussr_can_play_the_china_card_from_the_start
    @game.hint

    assert @game.china_card.playable_by?(USSR)
  end

  # The USSR places 6 more in Eastern Europe, then the US places 7 more in Western
  # Europe. This puts all of it in one country.
  def test_starting_influence
    assert_move_rejected @game, USSR, add_influence(USSR, "West Germany", 6)
    assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 6)

    assert_move_rejected @game, US, add_influence(US, "Poland", 7)
    assert_move_accepted @game, US, add_influence(US, "West Germany", 7)

    assert_equal(
      {
        "East Germany" => 3, "Finland" => 1, "Iraq" => 1, "North Korea" => 3,
        "Poland" => 6, "Syria" => 1
      },
      influence_on_the_board(USSR)
    )

    assert_equal(
      {
        "Australia" => 4, "Canada" => 2, "Iran" => 1, "Israel" => 1, "Japan" => 1,
        "Panama" => 1, "Philippines" => 1, "South Africa" => 1, "South Korea" => 1,
        "United Kingdom" => 5, "West Germany" => 7
      },
      influence_on_the_board(US)
    )
  end

  # The deck suddenly has a lot more cards in it, so the log says why.
  def test_log_says_when_there_are_new_cards
    play_whole_game

    lines = @game.game_log.lines

    assert_equal(
      ["The Mid War begins, and its cards are added to the deck.",
       "The Late War begins, and its cards are added to the deck."],
      lines.grep(/ War begins/)
    )

    # After the last turn of the war before it.
    [3, 7].zip(%w(Mid Late)) do |turn, war|
      ended  = lines.index { |line| line.include?("Rounds for Turn #{turn} have ended") }
      begins = lines.index { |line| line.include?("The #{war} War begins") }

      assert_operator ended, :<, begins
      assert_equal 1, lines[ended..begins].grep(/have ended/).size
    end
  end

  # Neither player does anything all game, so it lasts for every turn.
  def test_hands_and_turns_get_bigger_after_the_early_war
    turns = play_whole_game

    assert_equal (1..10).to_a, turns.map(&:number)

    early, later = turns.partition { |turn| turn.number <= 3 }

    assert_equal [[8, 8]], early.map(&:hand_sizes).uniq
    assert_equal [[9, 9]], later.map(&:hand_sizes).uniq

    # Each player has 6 action rounds in a turn, then 7.
    assert_equal [[USSR, US] * 6], early.map(&:action_rounds).uniq
    assert_equal [[USSR, US] * 7], later.map(&:action_rounds).uniq
  end

  def test_new_cards_are_added_for_the_mid_war_and_late_war
    turns = play_whole_game

    assert_equal %i(early),          phases_dealt(turns, 1..3)
    assert_equal %i(early mid),      phases_dealt(turns, 4..7)
    assert_equal %i(early late mid), phases_dealt(turns, 8..10)
  end

  # The USSR gains a point each for Europe, Asia, and holding the China Card.
  def test_ends_with_final_scoring
    play_whole_game

    assert_equal(-3, @game.victory_track.score)
    assert_equal USSR, @game.victory.winner
  end

  Turn = Struct.new(:number, :hand_sizes, :phases, :action_rounds)

  # Returns what happened in each turn.
  def play_whole_game
    assert_move_accepted @game, USSR, add_influence(USSR, "Poland", 6)
    assert_move_accepted @game, US,   add_influence(US, "West Germany", 7)

    turns = []

    turns << play_turn while @game.hint

    turns
  end

  # Both players lose their hands, so they have to pass every action round.
  def play_turn
    cards = [USSR, US].flat_map { |player| @game.hand(player) }

    turn = Turn.new(@game.turn.number, hand_sizes, cards.map(&:phase), [])

    @game.discards.merge(cards)
    [USSR, US].each { |player| @game.hands.clear(player) }

    # Defectors cancels the other headline, and does nothing else.
    choose_headline @game, USSR, "Nato"
    choose_headline @game, US,   "Defectors"

    while Arbitrators::CardPlay === @game.hint
      player = @game.hint.player
      turn.action_rounds << player

      assert_move_accepted @game, player, Instructions::Noop.new
    end

    turn
  end

  def phases_dealt(turns, numbers)
    turns.select { |turn| numbers.include?(turn.number) }.
      flat_map(&:phases).uniq.sort
  end

  def hand_sizes
    [USSR, US].map { |player| @game.hand(player).size }
  end

  def influence_on_the_board(player)
    @game.countries.
      select { |country| country.influence(player) > 0 }.
      sort_by(&:name).
      to_h { |country| [country.name, country.influence(player)] }
  end

end
