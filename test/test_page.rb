require "helper"
require "struggle/command_line"

# Fitting everything that a player needs into their window. See ScreenTest for the map, and
# SessionTest for whole games in different windows.

class PageTest < Struggle::Test

  ## The hand

  def test_hand
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel DuckAndCover AsiaScoring)

    assert_includes page(game),
      "USSR HAND  1 Fidel* (USSR 2)   2 Duck and Cover (US 3)   " \
      "3 Asia Scoring (scoring)   4 The China Card (4)"
  end

  def test_empty_hand
    game = Game.new
    start_action_round game, US

    assert_includes page(game), "US HAND    Empty"
  end

  def test_only_shows_the_hand_of_the_player
    game = Game.new
    give_cards game, US, "Nato"
    start_action_round game, USSR, holding: %w(Fidel)

    refute_includes page(game), "NATO"
  end

  def test_value_that_has_changed
    game = Game.new
    put_in_effect game, "Containment", by: US
    start_action_round game, US, holding: %w(DuckAndCover Nato)

    assert_includes page(game), "1 Duck and Cover (US 3→4)   2 NATO* (US 4)"
  end

  def test_china_card_that_is_face_down
    game = Game.new
    game.china_card.use
    game.china_card.transfer US
    start_action_round game, US, holding: %w(Fidel)

    assert_includes page(game), "1 Fidel* (USSR 2)   2 The China Card (face down)"
  end

  # These are faint, as they can't be the answer.
  def test_cards_that_can_not_be_used
    game = Game.new
    give_cards game, US, "AsiaScoring", "DuckAndCover"

    game.engine.add_work_item Arbitrators::DiscardToPrevent.new(
      player: US, minimum_value: 3, prevents: EmptyInstruction.new,
      passing: "Don't discard"
    )

    text = page(game, colour: true)

    assert_includes text, "\e[2m1 Asia Scoring (scoring)\e[0m"
    assert_includes text, "2 Duck and Cover (\e[94mUS\e[0m 3)"

    # Without the colour of the player, as that would stop it from being faint.
    game = Game.new
    give_cards game, US, "Fidel", "DuckAndCover"

    game.engine.add_work_item Arbitrators::DiscardToPrevent.new(
      player: US, minimum_value: 3, prevents: EmptyInstruction.new,
      passing: "Don't discard"
    )

    assert_includes page(game, colour: true),
      "\e[7mUS HAND  \e[0m  \e[2m1 Fidel* (USSR 2)\e[0m   2 Duck"
  end

  # Nothing is faint when the question isn't about cards.
  def test_hand_during_another_question
    game = Game.new
    give_cards game, USSR, "AsiaScoring"
    play_event game, "OlympicGames", player: US

    assert_includes page(game, colour: true),
      "\e[7mUSSR HAND\e[0m  1 Asia Scoring (scoring)   2 The China Card (4)"
  end

  # A long hand goes on to the next line, and lines up with the first one.
  def test_long_hand
    game = Game.new
    start_action_round game, US,
      holding: %w(HowILearnedToStopWorrying UsJapanMutualDefensePact LatinAmericanDeathSquads
                  NuclearTestBan)

    assert_includes page(game, size: [136, 50]).split("\n"),
      "US HAND    1 How I Learned to Stop Worrying* (2)   " \
      "2 US/Japan Mutual Defense Pact* (US 4)   3 Latin American Death Squads (2)"

    assert_includes page(game, size: [136, 50]).split("\n"),
      "           4 Nuclear Test Ban (4)"
  end

  def test_revealed_hand
    game = Game.new
    give_cards game, USSR, "Fidel"
    give_cards game, US,   "Nato"
    play_event game, "AldrichAmesRemix"

    text = page(game)

    assert_includes text, "USSR HAND  1 Fidel* (USSR 2)   2 The China Card (4)"
    assert_includes text, "US HAND    3 NATO* (US 4)"
  end

  ## What is written on the cards

  def test_hand_with_descriptions
    game = Game.new
    give_cards game, US, "Fidel", "AsiaScoring"

    fidel, scoring = %w(Fidel AsiaScoring).map { |ref| game.cards.find_by_ref(ref) }

    assert_equal [
      "US HAND",
      "1 Fidel* (USSR 2): #{fidel.description}",
      "2 Asia Scoring (scoring): #{scoring.description}"
    ], hand(game, US).with_descriptions.map(&:strip)

    assert_equal ["US HAND", "Empty"],
      hand(Game.new, US).with_descriptions.map(&:strip)

    # The name has to stand out from the rest.
    coloured = CommandLine::Hand.new(
      game, US, style: CommandLine::Style.new(enabled: true)
    ).with_descriptions

    assert_equal "\e[7mUS HAND  \e[0m", coloured.first

    assert_equal "\e[1m1 Fidel*\e[0m (\e[91mUSSR\e[0m 2): #{fidel.description}",
      coloured[1]
  end

  def test_everything_about_a_card
    game = Game.new

    {
      "Fidel"     => "Early War. Removed from the game after the event.",
      "BrushWar"  => "Mid War.",
      "Terrorism" => "Late War."
    }.each do |ref, line|
      card = game.cards.find_by_ref(ref)

      assert_equal [line, card.description], hand(game, US).about(card)
    end
  end

  def hand(game, player)
    CommandLine::Hand.new(game, player, style: CommandLine::Style.new(enabled: false))
  end

  ## The map

  def test_possible_countries_are_underlined
    game = Game.new
    game.countries.find("Cuba").add_influence(US, 1)
    game.countries.find("Haiti").add_influence(US, 1)

    game.engine.add_work_item Arbitrators::Coup.new(
      player: USSR, ops_counter: OpsCounter.new(2)
    )

    text = page(game, colour: true)

    assert_includes text, "\e[1;4mCuba\e[0m\e[1m ⚔              \e[0m 3"
    assert_includes text, "\e[4mHaiti\e[0m                1"
    assert_includes text, "Nicaragua            1"
  end

  ## The question

  def test_question_is_at_the_bottom
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)

    assert_equal ["US: Play a card   Type the number of a card", "? for help > "],
      page(game).split("\n").last(2)

    question = CommandLine::Question.for(game).answer("1")

    assert_equal [
      "US: Use Fidel for what?   2 ops. The USSR event happens as well",
      *CommandLine::Text.wrap(question.about.description, 148, indent: 0),
      "i influence   s the space race (roll 1 to 3)   e the event   b go back",
      "? for help > "
    ], page(game, question: question).split("\n").drop_while { |line| line !~ /^US: / }
  end

  # What is written on the card matters more than the rest of the hand or the events, once it
  # has been chosen. The map matters more than any of them.
  def test_text_of_the_card_that_was_chosen
    game = Game.new
    put_in_effect game, "Nato", by: US
    start_action_round game, US, holding: %w(Fidel)

    question = CommandLine::Question.for(game).answer("1")

    # This takes up four lines, which is as long as any of them are.
    question.define_singleton_method(:about) do
      Card.new(description: ("What it says. " * 36).strip)
    end

    parts = {
      map: "CENTRAL AMERICA", events: "IN EFFECT", hand: "US HAND", text: "What it says."
    }

    {
      50 => %i(map events hand text),
      40 => %i(map events hand text),
      39 => %i(map events text),
      37 => %i(map events text),
      36 => %i(map text),
      35 => %i(map events hand)
    }.each do |height, shown|
      screen = page(game, size: [132, height], question: question)

      assert_equal shown, parts.select { |_, part| screen.include?(part) }.keys,
        "#{height}\n#{screen}"

      assert_operator screen.split("\n").size, :<=, height
    end
  end

  # There isn't even a line for the prompt, so it goes after the choices.
  def test_text_of_a_card_in_a_short_window
    game = Game.new
    put_in_effect game, "Nato", by: US
    start_action_round game, US, holding: %w(Fidel)

    question = CommandLine::Question.for(game).answer("1")

    question.define_singleton_method(:about) do
      Card.new(description: ("What it says. " * 36).strip)
    end

    _, *text, choices = page(game, size: [132, 36], question: question).split("\n").last(6)

    assert_equal 4, text.size
    assert text.all? { |line| line.start_with?(/\S/) }, "Should all line up"
    assert choices.end_with?("b go back   ? for help > ")
  end

  # However long it is, it's always there in a window that the game is meant for.
  def test_text_of_every_card_fits
    game = busy_game
    plain = CommandLine::Style.new(enabled: false)

    # There's a frame around it as well.
    window = CommandLine::Frame.new(
      US, window: CommandLine::Window.new(136, 36), style: plain
    ).inside

    game.cards.each do |card|
      question = CommandLine::Question.for(game).answer("1")
      question.define_singleton_method(:about) { card }

      screen = page(game, size: [window.width, window.height], question: question)

      assert_includes screen.split.join(" "), card.description, card.name
      assert_includes screen, "CENTRAL AMERICA", card.name
      assert_operator screen.split("\n").size, :<=, window.height, card.name
    end
  end

  def test_message_is_shown_instead_of_the_help
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)

    assert_includes page(game, message: "There is no card 2"),
      "US: Play a card   There is no card 2."
  end

  def test_question_is_coloured_by_player
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)

    assert_includes page(game, colour: true, message: "There is no card 2"),
      "\e[1m\e[94mUS: Play a card\e[0m\e[0m   \e[93mThere is no card 2.\e[0m"

    question = CommandLine::Question.for(game).answer("1")

    choosing = page(game, colour: true, question: question)

    assert_includes choosing, "\e[1mi\e[0m influence   \e[1ms\e[0m the space race"
    assert choosing.end_with?("\e[1m?\e[0m for help > ")
  end

  ## Different windows
  #
  # What is below the map, and how much of the log there's room for. Empty lines are the
  # first to go, and then everything is squeezed together.

  def test_plenty_of_room
    assert_equal [
      "",
      "IN EFFECT  Marshall Plan, NATO, US/Japan Mutual Defense Pact, De Gaulle Leads " \
        "France, Warsaw Pact Formed, Willy Brandt, Flower Power,",
      "           The Reformer",
      "THIS TURN  US: Containment",
      "",
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "",
      "LATEST     line 58",
      "           line 59",
      "           line 60",
      "",
      "US: Play a card   Type the number of a card",
      "? for help > "
    ], below_map(busy_game, size: [140, 44])
  end

  def test_no_room_for_empty_lines
    assert_equal [
      "IN EFFECT  Marshall Plan, NATO, US/Japan Mutual Defense Pact, De Gaulle Leads " \
        "France, Warsaw Pact Formed, Willy Brandt, Flower Power,",
      "           The Reformer",
      "THIS TURN  US: Containment",
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "LATEST     line 56",
      "           line 57",
      "           line 58",
      "           line 59",
      "           line 60",
      "US: Play a card   Type the number of a card",
      "? for help > "
    ], below_map(busy_game, size: [140, 42])

    # Without any of the log, if that's what it takes.
    assert_equal [
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "US: Play a card   Type the number of a card",
      "? for help > "
    ], below_map(busy_game, size: [140, 36]).last(3)
  end

  # The prompt goes after the question, with some room left for typing.
  def test_squeezed_together
    assert_equal [
      "IN EFFECT Marshall Plan, NATO, US/Japan Mutual Defense Pact, De Gaulle Leads " \
        "France, Warsaw Pact Formed, Willy Brandt, Flower Power,",
      "The Reformer   THIS TURN US: Containment",
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "US: Play a card   Type the number of a card   ? for help > "
    ], below_map(busy_game, size: [140, 34])

    assert_equal(
      "i influence   s the space race (roll 1 to 3)   e the event   b go back   " \
        "? for help > ",
      below_map(busy_game, "1", size: [140, 35]).last
    )
  end

  # A question can be longer than the window, such as with influence in lots of countries.
  def test_squeezed_question_that_is_too_long
    game = busy_game

    move = Move.new(player: US, instruction: add_influence(US, "Italy"))

    question = CommandLine::ConfirmQuestion.new(
      game, [move], title: "Add 1 influence to #{"Somewhere " * 12}?"
    )

    *, first, second = page(game, question: question, size: [140, 35]).split("\n")

    assert first.start_with?("US: Add 1 influence to Somewhere")
    assert_equal 110, CommandLine::Text.size(first).ceil(-1)
    assert_match(
      /\A  (Somewhere )+\?   Press return for yes   y yes   b go back   \? for help > \z/,
      second
    )
  end

  # Discards are listed with the question, so there can be a lot of choices.
  def test_no_room_for_the_map
    lines = page(busy_game, size: [140, 33]).split("\n")

    assert_equal [
      "IN EFFECT  Marshall Plan, NATO, US/Japan Mutual Defense Pact, De Gaulle Leads " \
        "France, Warsaw Pact Formed, Willy Brandt, Flower Power,",
      "           The Reformer",
      "THIS TURN  US: Containment",
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "US: Play a card   Type the number of a card",
      'Type "map" to see the map',
      "? for help > "
    ], lines
  end

  # The cards in play and the hand are only as wide as the map, as the log is next to them.
  def test_log_next_to_the_map
    lines = below_map(busy_game, size: [180, 45])

    left, right = lines.map { |line| [line[0, 130].to_s.rstrip, line[133..].to_s] }.transpose

    assert_equal [
      "",
      "IN EFFECT  Marshall Plan, NATO, US/Japan Mutual Defense Pact, De Gaulle Leads " \
        "France, Warsaw Pact Formed, Willy Brandt,",
      "           Flower Power, The Reformer",
      "THIS TURN  US: Containment",
      "",
      "US HAND    1 Fidel* (USSR 2→3)   2 Duck and Cover (US 3→4)",
      "", "", "", "", "", "",
      "US: Play a card   Type the number of a card",
      "? for help >"
    ], left

    assert_equal [*50.upto(60).map { |number| "line #{number}" }, "", "", ""], right
  end

  # There's no room for everything here, but the hand and the question are still shown.
  def test_wide_window_that_is_too_short
    text = page(busy_game, size: [180, 30])

    assert_includes text, "US HAND    1 Fidel"
    assert_includes text, "US: Play a card"
  end

  def test_titles_stand_out
    roomy    = page(busy_game, size: [140, 44], colour: true)
    squeezed = page(busy_game, size: [140, 34], colour: true)

    assert_includes roomy,    "\e[7mTHIS TURN\e[0m  US: Containment"
    assert_includes squeezed, "\e[7mTHIS TURN\e[0m US: Containment"

    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel)
    assert_move_accepted game, USSR, play_card(USSR, "Fidel", INFLUENCE)

    assert_includes page(game, colour: true), "\e[7mPLAYING  \e[0m  Fidel"
  end

  # The map is always the same height in the same window, whatever else there is.
  def test_empty_lines_in_the_map
    { 37 => 30, 38 => 31 }.each do |window, map|
      lines = page(Game.new.tap { |game| start_action_round game, US },
                   size: [140, window]).split("\n")

      assert_equal map - 1, lines.index { |line| line.include?("South Africa ") }
    end
  end

  def test_log_is_coloured_by_who_decided
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)
    game.hint

    game.game_log.write "  US: Play NATO for the event", "US is next", "USSR: Pass"

    text = page(game, colour: true)

    assert_includes text, "\e[94mUS: Play NATO for the event\e[0m\n"
    assert_includes text, "           US is next\n"
    assert_includes text, "\e[91mUSSR: Pass\e[0m\n"
    assert_includes text, "\e[7mLATEST   \e[0m  "

    wide = page(game, colour: true, size: [180, 45])

    assert_includes wide, "\e[7mLATEST#{" " * 41}\e[0m\n"
  end

  def busy_game
    Game.new.tap do |game|
      %w(MarshallPlan Nato UsJapanMutualDefensePact DeGaulleLeadsFrance
         WarsawPactFormed WillyBrandt FlowerPower TheReformer).each do |card_ref|
        game.events_in_effect.add card_ref
      end

      put_in_effect game, "Containment", by: US
      start_action_round game, US, holding: %w(Fidel DuckAndCover)
      game.hint

      1.upto(60) { |number| game.game_log.write "line #{number}" }
    end
  end

  # The lines below the map, after typing each of these.
  def below_map(game, *typed, size:)
    question = typed.reduce(CommandLine::Question.for(game)) do |asked, text|
      asked.answer(text)
    end

    lines = page(game, size: size, question: question).split("\n")

    lines.drop(lines.index { |line| line.include?("South Africa ") } + 1)
  end

  def test_log_is_next_to_the_map_in_a_wide_window
    game = game_with_log

    wide = page(game, size: [173, 50]).split("\n")

    assert_match(/TURN \d.* LATEST\z|SETUP +LATEST\z/, wide.first.rstrip)
    assert_match(/ line 60\z/, wide[-4])

    narrow = page(game, size: [172, 50]).split("\n")

    refute_includes narrow.first, "LATEST"
    assert_match(/\A {11}line 60\z/, narrow[-4])
  end

  def test_as_much_of_the_log_as_there_is_room_for
    game = game_with_log

    { [148, 39] => 39, [161, 43] => 43, [178, 51] => 51 }.each do |size, height|
      lines = page(game, size: size).split("\n")

      assert_equal height, lines.size
      assert_includes lines.join("\n"), "line 60"
      refute_includes lines.join("\n"), "line 1\n"
    end
  end

  # Empty lines are the first to go.
  def test_short_window
    game = game_with_log

    lines = page(game, size: [136, 36]).split("\n")

    assert_operator lines.size, :<=, 36
    refute_includes lines, ""
    assert_includes lines.join("\n"), "line 60"
  end

  # Discards are listed with the question, so there can be a lot of choices.
  def test_map_is_left_out_if_there_is_no_room_for_it
    game = Game.new
    game.cards.reject(&:scoring?).first(60).each { |card| game.discards << card }
    play_event game, "SaltNegotiations", player: US

    lines = page(game, size: [136, 36]).split("\n")

    assert_operator lines.size, :<=, 36
    refute_includes lines.join("\n"), "CENTRAL AMERICA"
    assert_includes lines, 'Type "map" to see the map'

    assert_includes page(game, size: [148, 63]), "CENTRAL AMERICA"
  end

  def test_window_without_a_terminal
    assert_operator CommandLine::Window.current.width,  :>, 0
    assert_operator CommandLine::Window.current.height, :>, 0
  end

  ## Text

  def test_wrapping
    text = CommandLine::Text

    assert_equal [""],                             text.wrap("", 7)
    assert_equal ["one two", "  three", "  four"], text.wrap("one two three four", 7)
    assert_equal ["one"],                          text.wrap("one", 2)

    # Exactly as wide as there's room for, but no wider.
    assert_equal ["one two"],      text.wrap("one two", 7)
    assert_equal ["one", "  two"], text.wrap("one two", 6)

    # Colours don't take up any room.
    assert_equal ["\e[1mone\e[0m two"], text.wrap("\e[1mone\e[0m two", 7)

    # Any other spaces are kept, except at the start of a line.
    assert_equal ["one   two"],    text.wrap("one   two", 9)
    assert_equal ["one", "  two"], text.wrap("one   two", 8)
  end

  def test_padding
    text = CommandLine::Text

    assert_equal "one  ", text.pad("one", 5)
    assert_equal "one",   text.pad("one", 2)
  end

  def test_flowing
    text = CommandLine::Text

    assert_equal ["one two  three", "four"], text.flow(["one two", "three", "four"], 14)
    assert_equal ["one two", "three  four"], text.flow(["one two", "three", "four"], 13)
    assert_equal [],                         text.flow([], 13)
  end

  def game_with_log
    Game.new.tap do |game|
      start_action_round game, US, holding: %w(Fidel)
      game.hint
      1.upto(60) { |number| game.game_log.write "line #{number}" }
    end
  end

  def page(game, size: [148, 39], question: CommandLine::Question.for(game),
           message: nil, colour: false)
    CommandLine::Page.new(
      game, question, window: CommandLine::Window.new(*size), message: message,
      style: CommandLine::Style.new(enabled: colour)
    ).to_s
  end

end
