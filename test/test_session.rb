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

  # See NewsTest.
  def test_cards_are_explained_when_passing_the_keyboard
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint
    start_action_round record.game, US, holding: %w(Containment)

    card   = record.game.cards.find_by_ref("Containment")
    number = record.game.hand(US).count

    *, news = screens("", "#{number}e", record: record, size: [1000, 60])

    assert_includes news, "It's the USSR's turn to decide"
    assert_match(/^US: Play Containment for the event\nContainment \(US event, 3 ops\): /, news)
    assert_includes news, card.description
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

  def test_commands
    *, asking, commands, question = screens("", "?", "")

    assert_includes asking.lines.last, "? for help > "

    # Both players can look at this, so it doesn't have a frame.
    assert_equal [
      "What you can type instead of an answer".ljust(148),
      "",
      "hand        your hand, with what is written on each card",
      "card nato   any card, by the start of its name",
      "card 3      the third card in your hand",
      "log         everything that has happened",
      "effects     everything in effect, and what it does",
      "map         the map by itself",
      "undo        take back the latest move",
      "quit        stop playing, and continue another time",
      "",
      "Press return to go back > "
    ], commands.split("\n")

    assert_includes question, "USSR: Add influence (6 left)"
  end

  # Each of them does something, instead of being an answer that doesn't make sense.
  def test_every_command_works
    (CommandLine::Session::COMMANDS.keys - %w(undo quit)).each do |command|
      *, shown, question = screens("", command, "b")

      refute_includes shown, "USSR: Add influence", command
      assert_includes question, 'USSR: Add influence (6 left)   Type countries', command
    end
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

  # With what is written on each card, and a reminder of what is in effect. Only for the
  # player whose hand it is.
  def test_hand
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint
    put_in_effect record.game, "Nato", by: US
    put_in_effect record.game, "FlowerPower", by: USSR

    *, hand, question = screens("", " HAND ", "", record: record, size: [161, 50])

    assert_includes hand, "USSR EYES ONLY"
    assert_includes hand, "What you are holding"
    assert_match(/^ +USSR HAND +$/, hand)
    assert_match(/^ +$\n +IN EFFECT  NATO, Flower Power +$/, hand)
    assert_includes hand, "Press return to go back > "
    refute_includes hand, "US HAND  "

    # There can be a new line in the middle of a description.
    text = hand.split.join(" ")

    record.game.hand(USSR).each.with_index(1) do |card, number|
      assert_includes text, "#{number} #{card.name}"
      assert_includes text, card.description
    end

    assert_includes text, "9 The China Card (4)"
    assert_includes question, "USSR: Add influence (6 left)"

    assert_equal [161], hand.split("\n").map(&:size).uniq, "Should fit inside the frame"
  end

  # Otherwise there's nothing to leave a line for.
  def test_hand_when_nothing_is_in_effect
    *, hand = screens("", "hand", size: [161, 50])

    refute_match(/^ +$\n^ +$/, hand)
    refute_includes hand, "IN EFFECT"
  end

  # Some events let a player see both of them.
  def test_hand_that_was_revealed
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint
    record.game.events_this_turn.add "AldrichAmesRemix", US, RevealedHand.new

    *, hand = screens("", "hand", record: record, size: [161, 63])

    assert_equal %w(USSR US), hand.scan(/^ +(USSR|US) HAND/).flatten
    assert_includes hand.split.join(" "), record.game.hand(US).first.description
  end

  # The rest is on the next screen, which has a frame as well.
  def test_hand_that_does_not_fit
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint

    *pages, question = screens("", "hand", *[""] * 9, record: record, size: [136, 14]).
      drop(2).take_while { |screen| screen.include?("What you are holding") }.push("end")

    assert_operator pages.size, :>, 1
    assert_equal "end", question
    assert pages.all? { |page| page.split("\n").size <= 14 }

    assert_equal [*["more, or b to go back"] * (pages.size - 1), "return to go back"],
      pages.map { |page| page[/more, or b to go back|return to go back/] }

    record.game.hand(USSR).each do |card|
      assert_includes pages.join(" ").split.join(" "), card.description
    end
  end

  def test_card_by_name_or_number
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint

    first = record.game.hand(USSR).first
    nato  = record.game.cards.find_by_ref("Nato")

    { "card nato" => nato, " CARD  NAT " => nato, "card 1" => first }.each do |typed, card|
      *, text, question = screens("", typed, "", record: record, size: [161, 43])

      # It could be in a hand, so it's only for the player who asked.
      assert_includes text, "USSR EYES ONLY"
      assert_includes text, card.name
      assert_includes text.split.join(" "), card.description
      assert_includes text, "Press return to go back > "
      assert_includes question, "USSR: Add influence (6 left)"
    end
  end

  # What it would be worth to the player who asked.
  def test_value_of_a_card
    record = GameRecord.new(StringIO.new, seed: 1)
    record.game.hint
    put_in_effect record.game, "BrezhnevDoctrine", by: USSR

    *, text = screens("", "card fidel", record: record, size: [161, 43])

    assert_match(/^ +Fidel\* \(USSR 2→3\) +$/, text)
  end

  def test_card_that_can_not_be_found
    {
      "card"        => 'Type a name or a number after it, such as "card nato".',
      "card narnia" => 'There is no "narnia".',
      "card 42"     => "There is no card 42.",
      "card war"    => '"war" could be Warsaw Pact Formed or Wargames.',
      "card s"      => '"s" could be 12 cards.'
    }.each do |typed, message|
      *, question = screens("", typed)

      assert_includes question, "USSR: Add influence (6 left)   #{message}"
    end
  end

  ## Taking back a move

  def test_undo
    *, asking, question = screens("", "poland 2", "", " UNDO ", " Y ", size: [161, 43])

    # Doesn't have a frame, as it only says what is in the log.
    assert_includes asking, "Take back the latest move?"
    assert_match(/^2 USSR influence added -> Poland/, asking)
    assert asking.end_with?("Type y to take it back, or press return to keep it > ")

    # The same player carries on, so the keyboard isn't passed.
    assert_includes question, "USSR: Add influence (6 left)"
  end

  def test_undo_is_only_a_question
    ["", "n", "yes?"].each do |answer|
      *, question = screens("", "poland 2", "", "undo", answer)

      assert_includes question, "USSR: Add influence (4 left)"
    end
  end

  # The last point of influence ends a turn by itself, so this is where a player notices
  # their mistake. The other one hasn't pressed return yet.
  def test_undo_while_passing_the_keyboard
    record = GameRecord.new(StringIO.new, seed: 1)

    *, passing, asking, waiting, question =
      screens("", "poland 6", "", " UNDO ", "y", "", record: record)

    assert_includes passing, "It's the US's turn to decide"
    assert_match(/^6 USSR influence added -> Poland/, asking)

    # Somebody else might be looking at the screen by now.
    assert_includes waiting, "It's the USSR's turn to decide"
    assert_includes waiting, "The latest move was taken back."
    refute_includes waiting, "HAND"

    assert_includes question, "USSR: Add influence (6 left)"
    assert_influence record.game, "Poland"
  end

  def test_undo_that_is_not_possible
    *, question = screens("", "undo")

    assert_includes question,
      "USSR: Add influence (6 left)   There is nothing to take back."

    # Still waiting for the same player.
    *, waiting = screens("undo")

    assert_includes waiting, "It's the USSR's turn to decide"
    assert_includes waiting, "There is nothing to take back.\nPress return when only"
  end

  # The US has looked at their hand, so it isn't up to the USSR any more.
  def test_undo_if_both_agree
    file   = StringIO.new
    record = GameRecord.new(file, seed: 1)

    *, asking, waiting, question = screens(
      "", "poland 6", "", "", "undo", " AGREE ", "", record: record, size: [161, 43]
    )

    assert_includes asking, "You would both have to agree to take this back, as the US has " \
      "already seen it"

    assert_match(/^6 USSR influence added -> Poland/, asking)
    refute_includes asking, "EYES ONLY"

    assert asking.end_with?(
      'If you both agree, type "agree" to take it back, or press return to keep it > '
    )

    # They are both looking at the screen, so the next hand has to wait.
    assert_includes waiting, "It's the USSR's turn to decide"
    assert_includes waiting, "The latest move was taken back."
    assert_includes question, "USSR: Add influence (6 left)"

    # The dice are different from now on.
    assert_kind_of Integer, JSON.parse(file.string.lines.last)["seed"]
  end

  def test_one_player_can_not_agree_alone
    ["y", "", "yes"].each do |answer|
      *, question = screens("", "poland 6", "", "", "undo", answer)

      assert_includes question, "US: Add influence (7 left)"
    end
  end

  # The same player is asked again, but the other one was looking at the screen as well.
  def test_hand_is_hidden_after_both_agreed
    record = GameRecord.new(StringIO.new, seed: 1)

    play "", "poland 2", "", record: record
    *, waiting = screens("", "undo", "agree", record: record)

    assert_includes waiting, "Press return when only the USSR can see the screen"
    refute_includes waiting, "USSR HAND"
  end

  # The US hasn't read anything yet, so they still need to see it all.
  def test_other_player_does_not_miss_any_news
    *, news = screens("", "poland 6", "", "undo", "y", "", "hungary 6", "")

    assert_includes news, "It's the US's turn to decide"
    assert_match(/US influence added -> Panama/, news)
    assert_match(/^6 USSR influence added -> Hungary/, news)
  end

  # They had already read further than this, before it was taken back.
  def test_news_after_going_back_a_long_way
    *, news = screens(
      "", "poland 6", "", "", "italy 7", "", "",
      "undo", "agree", "", "undo", "agree", "", "hungary 6", ""
    )

    assert_includes news, "It's the US's turn to decide"
    assert_match(/^6 USSR influence added -> Hungary/, news)
  end

  # A headline is a secret, and the other player could be looking at this screen.
  def test_undo_does_not_give_away_a_headline
    record = GameRecord.new(StringIO.new, seed: 1)

    *, asking = screens("", "poland 6", "", "", "italy 7", "", "", "1y", "undo",
                        record: record)

    assert_match(/^USSR has chosen a headline$/, asking)
    refute_includes asking, record.game.headlines.get(USSR).name
  end

  # Such as starting a nuclear war by mistake.
  def test_undo_the_end_of_the_game
    record = GameRecord.new(StringIO.new, seed: 1)

    # The next move ends it.
    record.game.hint
    record.game.define_singleton_method(:accept) do |move|
      super(move)
      engine.halt
    end

    *, ending, asking, waiting, question =
      screens("", "poland 2", "", "undo", "y", "", record: record)

    assert_includes ending, "It's a draw"
    assert_includes asking, "Take back the latest move?"
    assert_includes waiting, "It's the USSR's turn to decide"
    assert_includes question, "USSR: Add influence (6 left)"
  end

  # It's in the file, so it's still undone when the game is continued.
  def test_undo_is_kept
    file = StringIO.new

    play "", "poland 2", "", "undo", "y", "hungary 3", "",
      record: GameRecord.new(file, seed: 1)

    file.rewind
    game = GameRecord.continue(file).game

    assert_influence game, "Poland"
    assert_influence game, "Hungary", ussr: 3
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
