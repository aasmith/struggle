require "helper"
require "stringio"
require "struggle/command_line"

# Two people playing at the same keyboard. See TypedGamesTest for whole games.

class SessionTest < Struggle::Test

  def test_whole_screen_is_cleared_and_then_put_back
    text = play("", "quit")

    assert text.start_with?("\e[?1049h\e[H\e[2J")
    assert text.end_with?("\e[?1049l")
  end

  # The USSR goes first when a game is set up.
  def test_hand_is_not_shown_until_the_player_is_ready
    waiting, question = screens("")

    assert_includes waiting, "It's the USSR's turn to decide"
    assert_includes waiting, "Press return when only the USSR can see the screen > "
    refute_includes waiting, "USSR HAND"

    assert_includes question, "USSR HAND"
    assert_includes question, "USSR: Add influence (6 left)"
  end

  # Only the page with their hand has a frame. Both players can look at the rest.
  def test_frame_shows_who_can_look
    typed = ["", "log", "b", "map", "", "poland 6", "", ""]

    frames = play(*typed, size: [161, 43]).split(CommandLine::Session::CLEAR).drop(1).
      map { |screen| screen[/(USSR|US) EYES ONLY/, 1] }

    waiting = log = map = nil

    assert_equal [
      waiting, "USSR", log, "USSR", map, "USSR", "USSR", waiting, "US"
    ], frames
  end

  # What one player did is there for the other to read, before their own hand.
  def test_passing_the_keyboard
    *, confirm, waiting, question = screens("", "poland 6", "", "")

    assert_includes confirm, "USSR: Add 6 influence to Poland?"

    assert_includes waiting, "Press return when only the US can see the screen"
    assert_match(/6 USSR influence added -> Poland/, waiting)
    refute_includes waiting, "HAND"

    assert_includes question, "US HAND"
    refute_includes question, "USSR HAND"
  end

  # Only what is new since the same player last decided something.
  def test_news_does_not_start_from_the_beginning
    *, news = screens("", "poland 6", "", "", "italy 7", "")

    assert_includes news, "Press return when only the USSR"
    assert_match(/7 +US influence added -> Italy/, news)
    refute_match(/influence added -> Poland/, news)
  end

  def test_same_player_carries_on
    *, question = screens("", "poland 2", "")

    assert_includes question, "USSR: Add influence (4 left)"
  end

  def test_mistakes_are_explained
    *, question, next_question = screens("", "italy", "poland")

    assert_includes question, "USSR: Add influence (6 left)   Italy isn't possible right now."
    refute_includes next_question, "Italy isn't possible"
  end

  def test_log
    *, log, question = screens("", "LOG", " B ")

    assert_includes log, "Press return for earlier, or b to go back > "
    assert_includes log, "Everything so far"
    assert_match(/influence added -> Panama/, log)
    assert_includes question, "USSR: Add influence (6 left)"
  end

  # The latest lines come first, and then the ones before them.
  def test_log_that_does_not_fit
    *, first, second = screens("", "log", "", size: [136, 12])

    hidden = first[/^(\d+) earlier lines/, 1].to_i

    assert_operator hidden, :>, 0
    assert_equal 12, first.split("\n").size
    assert_includes second, "Everything so far"
    assert_operator second[/^(\d+) earlier lines/, 1].to_i, :<, hidden
    assert_empty first.split("\n")[2..8] & second.split("\n")[2..8]

    # Going back from there, and carrying on until there aren't any more.
    back     = screens("", "log", " B ", size: [136, 12])
    earliest = screens("", "log", *[""] * 20, size: [136, 12])

    assert_includes back.last, "USSR: Add influence (6 left)"
    assert_includes earliest.last, "USSR: Add influence (6 left)"
    refute_includes earliest[-2], "earlier lines"
  end

  def test_map
    *, map, question = screens("", "map", "")

    # Without any empty lines, as this is for short windows.
    assert_includes map, "CENTRAL AMERICA"
    assert_equal 29, map.split("\n").index { |line| line.include?("South Africa ") }
    assert_equal "Press return to go back > ", map.split("\n").last
    refute_includes map, "HAND"
    assert_includes question, "USSR: Add influence (6 left)"
  end

  # Anything typed afterwards isn't for the game. It works wherever there's something to
  # type.
  def test_quit
    ["quit", " QUIT "].each do |quit|
      assert_equal 1, screens(quit, "").size
      assert_equal 2, screens("", quit, "log").size
      assert_equal 3, screens("", "log", quit, "").size
    end
  end

  # Both players can know about these, so there's no hand and no frame.
  def test_effects
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint
    record.game.events_in_effect.add "Nato", effect: "Something has changed."

    *, effects, question = screens("", " EFFECTS ", "", record: record, size: [161, 43])

    assert_equal [
      "What is in effect".ljust(161), "", "IN EFFECT", "NATO: Something has changed.", "",
      "Press return to go back > "
    ], effects.split("\n")

    assert_includes question, "USSR: Add influence (6 left)"
  end

  # Starts at the top, unlike the log, as the latest one isn't any more important.
  def test_effects_that_do_not_fit
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint

    record.game.cards.first(20).each do |card|
      record.game.events_in_effect.add card.ref, effect: "Something has changed."
    end

    names  = record.game.cards.first(20).map(&:name)
    *pages, question = screens("", "effects", "", "", "", record: record, size: [136, 12]).drop(2)

    shown = pages.flat_map { |page| page.scan(/^(.*): Something has changed/).flatten }

    assert_equal 3, pages.size
    assert_equal names, shown
    assert pages.all? { |page| page.split("\n").size <= 12 }

    assert_equal ["Press return for more, or b to go back > "] * 2 +
      ["Press return to go back > "], pages.map { |page| page.split("\n").last }

    assert_includes question, "USSR: Add influence (6 left)"

    # Going back from the first page.
    assert_includes screens("", "effects", " B ", record: record, size: [136, 12]).last,
      "USSR: Add influence (6 left)"
  end

  # Some of them need more than one line, so there isn't room for the same number of events
  # on every page.
  def test_how_many_lines_fit
    short, long = "Short", "Long " * 50

    {
      [short, short, short, long] => 3,
      [long, short, short, short] => 2,
      [long, long]                => 1,

      # There has to be at least one, or it would never get to the end.
      [long * 9, short] => 1
    }.each do |lines, count|
      assert_equal count, CommandLine::Notice.count_first(
        lines, window: CommandLine::Window.new(136, 7),
        style: CommandLine::Style.new(enabled: false)
      )
    end
  end

  # The same as quitting, which is what Ctrl-D does.
  def test_end_of_the_input
    assert play("").end_with?("\e[?1049l")
  end

  # Starts with everything that happened before the first question.
  def test_passing_the_keyboard_looks_like_this
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint

    lines = record.game.game_log.lines.map(&:strip)

    assert_equal [
      "It's the USSR's turn to decide".ljust(148), "", *lines, "",
      "Press return when only the USSR can see the screen > "
    ], screens(record: record).first.split("\n")

    assert_includes play(record: GameRecord.new(StringIO.new, seed: 1)),
      "\e[7m#{"It's the USSR's turn to decide".ljust(148)}\e[0m\n\n"
  end

  def test_ending
    { US => "The US wins", USSR => "The USSR wins", nil => "It's a draw" }.
      each do |winner, text|
        record = GameRecord.new(StringIO.new, seed: 1)
        record.game.hint
        record.game.victory.winner = winner
        record.game.engine.halt

        input = StringIO.new("\n\n")

        ending, *others = screens(record: record, input: input)

        assert_includes ending, text
        assert ending.end_with?("Press return to finish > ")
        assert_empty others

        # Waits, or the screen would be gone before anyone could read it.
        assert_equal 1, input.pos
      end
  end

  # Everything that is printed after typing each of these.
  def play(*typed, size: [148, 39], record: GameRecord.new(StringIO.new, seed: 1),
           input: StringIO.new(typed.map { |text| "#{text}\n" }.join))
    output = StringIO.new

    CommandLine::Session.new(
      record, input: input, output: output,
      window: -> { CommandLine::Window.new(*size) }
    ).play

    output.string
  end

  # Each screen, without the codes for colours and for leaving the game.
  def screens(*typed, **options)
    play(*typed, **options).delete_suffix(CommandLine::Session::LEAVE).
      split(CommandLine::Session::CLEAR).drop(1).
      map { |screen| screen.gsub(CommandLine::Style::ESCAPE, "") }
  end

end
