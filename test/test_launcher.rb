require "helper"
require "stringio"
require "time"
require "tmpdir"
require "struggle/command_line"

# Starting a game, and carrying on with it another time.

class LauncherTest < Struggle::Test

  # The USSR places all of their influence, and then the US stops.
  ONE_MOVE = ["", "poland 6", "", "quit"]

  def setup
    @folder = Dir.mktmpdir
  end

  def teardown
    FileUtils.remove_entry @folder
  end

  ## Starting a new game

  def test_new_game_when_there_are_no_others
    text = run_with("", "quit")

    refute_includes text, "These games aren't finished"
    assert_includes text, "USSR: Add influence (6 left)"
    assert_equal 1, paths.size

    # Only a big enough window has the whole frame.
    assert_includes text, "USSR EYES ONLY"
  end

  def test_folder_is_made_if_it_is_missing
    FileUtils.remove_entry @folder

    run_with("quit")

    assert_equal 1, paths.size
  end

  def test_says_where_the_record_is
    text = run_with(*ONE_MOVE)

    assert text.end_with?(
      "The record of this game is in #{paths.first}\nStart again to continue it.\n"
    )
  end

  def test_finished_game_can_not_be_continued
    record = GameRecord.new
    record.game.hint
    record.game.engine.halt

    games = CommandLine::SavedGames.new(@folder)

    games.define_singleton_method(:start) do |&play|
      play.call record
      "somewhere"
    end

    text = run_with("", games: games)

    assert_includes text, "It's a draw"
    assert text.end_with?("The record of this game is in somewhere\n")
  end

  ## Continuing

  def test_list_of_games
    save "2027-01-01-120000", *ONE_MOVE
    save "2026-12-31-090500", *ONE_MOVE[0..2], "", "italy 7", ""

    text = run_with("quit")

    assert_equal <<~LIST.chomp, text
      These games aren't finished:

         1  January 1 at 12:00     SETUP                       even
         2  December 31 at 09:05   TURN 1, HEADLINES           even

      Press return to continue 1, or type another number, or n for a new game\s>\s
    LIST
  end

  # The latest is the one that was played last, and not the one that was started last.
  def test_order_of_the_list
    save "2026-12-31-090500", *ONE_MOVE
    save "2027-01-01-120000", *ONE_MOVE

    time = Time.new(2027, 1, 2, 15, 30)
    File.utime time, time, paths.first

    assert_match(/1  January 2 at 15:30 .*2  January 1 at 12:00 /m, run_with("quit"))
  end

  def test_list_is_coloured
    save "2026-12-31-090500", *ONE_MOVE

    output = StringIO.new
    games  = CommandLine::SavedGames.new(@folder)
    list   = games.unfinished.each { |saved| saved.game.victory_track.award US, 3 }

    games.define_singleton_method(:unfinished) { list }
    launcher(%w(quit), output, games: games).run

    assert_includes output.string, "\e[1m 1\e[0m  "
    assert_includes output.string, "\e[94mUS +3\e[0m\n"
  end

  def test_continue_the_latest
    save "2026-12-31-090500", "", "poland", "", "quit"
    save "2027-01-01-120000", *ONE_MOVE

    text = run_with("", "", "italy 7", "", "quit")

    assert_includes text, "It's the US's turn to decide"
    assert_includes text, "US: Add influence (7 left)"

    # Nothing is added to the other one.
    assert_equal [5, 3], [paths.last, paths.first].map { |path| File.readlines(path).size }

    assert_influence replay(paths.last), "Poland", ussr: 6
    assert_influence replay(paths.last), "Italy",  us: 7

    assert text.end_with?(
      "The record of this game is in #{paths.last}\nStart again to continue it.\n"
    )
  end

  def test_continue_another
    save "2026-12-31-090500", "", "poland", "", "quit"
    save "2027-01-01-120000", *ONE_MOVE

    text = run_with(" 2 ", "", "quit")

    assert_includes text, "USSR: Add influence (5 left)"
  end

  def test_start_a_new_game_instead
    save "2026-12-31-090500", *ONE_MOVE

    text = run_with("N", "", "quit")

    assert_includes text, "USSR: Add influence (6 left)"
    assert_equal 2, paths.size

    assert_match(/\A\d{4}-\d\d-\d\d-\d{6}\.jsonl\z/, File.basename(paths.last))
    assert_includes text, "The record of this game is in #{paths.last}"
  end

  def test_asks_again_if_there_is_no_such_number
    save "2026-12-31-090500", *ONE_MOVE

    text = run_with("2", "0", "junk", "quit")

    assert_equal 4, text.scan("Press return to continue 1").size
  end

  def test_change_of_mind
    save "2026-12-31-090500", *ONE_MOVE

    [run_with("quit"), run_with].each do |text|
      assert text.end_with?("or n for a new game > ")
    end

    assert_equal 1, paths.size
  end

  # Pressing Ctrl-C shouldn't look like a crash.
  def test_interrupted
    save "2026-12-31-090500", *ONE_MOVE

    input = StringIO.new
    input.define_singleton_method(:gets) { raise Interrupt }

    output = StringIO.new

    begin
      CommandLine::Launcher.new(
        CommandLine::SavedGames.new(@folder), input: input, output: output
      ).run
    rescue Interrupt
      # Otherwise Minitest thinks that somebody wants to stop the tests.
      flunk "Should have been rescued"
    end

    assert output.string.end_with?("or n for a new game > ")
  end

  # There's nothing to continue.
  def test_game_without_any_moves_is_not_listed
    save "2026-12-31-090500", "", "quit"

    refute_includes run_with("quit"), "These games aren't finished"
  end

  def test_finished_game_is_not_listed
    save "2026-12-31-090500", *ONE_MOVE

    # The quickest way to finish a game is to start a nuclear war.
    playing(paths.first) do |record|
      random = Random.new(1)

      while move = record.game.possible_moves.shuffle(random: random).
                     find { |possible| record.game.engine.accepts?(possible) }
        record.accept move
      end
    end

    refute_includes run_with("quit"), "These games aren't finished"
  end

  ## Games that can't be continued

  # Such as after one of the rules was fixed. Says which move it was, but not what it was
  # for, as that could be a secret.
  def test_game_that_can_not_be_repeated
    save "2026-12-31-090500", *ONE_MOVE
    path = paths.first

    line = { player: "US", instruction: "Coup",
             arguments: { player: "US", country_name: "Iran" }, text: "A secret" }

    File.write(path, JSON.generate(line) + "\n", mode: "a")
    touch path

    before = File.read(path)
    text   = run_with("", "", "quit")

    assert_includes text, "      December 31 at 09:05   Can't be continued, as move 2, by " \
      "the US before turn 1, isn't allowed now (2026-12-31-090500.jsonl)\n"

    assert_includes text, "Press return for a new game > "
    refute_includes text, "A secret"

    assert_equal before, File.read(path)
    assert_equal 2, paths.size
  end

  # The games that do work are still numbered from 1.
  def test_game_that_crashes_does_not_affect_the_others
    save "2026-12-31-090500", *ONE_MOVE
    save "2027-01-01-120000", *ONE_MOVE

    File.write(paths.last, "{}\n")
    touch paths.last

    text = run_with("1", "", "quit")

    assert_includes text, "Can't be continued, as something went wrong"
    assert_includes text, "US: Add influence (7 left)"
  end

  def test_damaged_file
    save "2026-12-31-090500", *ONE_MOVE

    File.write paths.first, "junk\n", mode: "a"

    assert_includes run_with("quit"), "Can't be continued, as the file is damaged"
  end

  def test_game_that_is_open_in_another_window
    save "2026-12-31-090500", *ONE_MOVE

    playing(paths.first) do
      text = run_with("quit")

      assert_includes text, "Open in another window (2026-12-31-090500.jsonl)"
      refute_includes text, "continue 1"
    end

    refute_includes run_with("quit"), "Open in another window"

    # The same for a game that has only just started.
    CommandLine::SavedGames.new(@folder).start do
      assert_includes run_with("quit"), "Open in another window"
    end
  end

  # Somebody might open it after the list was shown.
  def test_game_that_has_just_been_opened_in_another_window
    save "2026-12-31-090500", *ONE_MOVE

    games = CommandLine::SavedGames.new(@folder)
    list  = games.unfinished
    games.define_singleton_method(:unfinished) { list }

    playing(paths.first) do
      assert run_with("", games: games).end_with?("That game is open in another window.\n")
    end

    assert_equal 3, File.readlines(paths.first).size
  end

  def paths
    Dir.glob(File.join(@folder, "*.jsonl")).sort
  end

  # Plays a game, and makes it look as if that was at the time in its name.
  def save(name, *typed)
    before = paths

    Dir.mktmpdir do |folder|
      output = StringIO.new

      launcher(typed, output, games: CommandLine::SavedGames.new(folder)).run

      FileUtils.mv Dir.glob(File.join(folder, "*")).first, File.join(@folder, "#{name}.jsonl")
    end

    touch (paths - before).first
  end

  def touch(path)
    time = Time.strptime(File.basename(path, ".jsonl"), "%Y-%m-%d-%H%M%S")

    File.utime time, time, path
  end

  def playing(path, &block)
    CommandLine::SavedGames.new(@folder).continue(path, &block)
  end

  def replay(path)
    File.open(path) { |file| GameRecord.replay(file) }
  end

  # Everything that is printed after typing each of these, without the colours.
  def run_with(*typed, games: CommandLine::SavedGames.new(@folder))
    output = StringIO.new

    launcher(typed, output, games: games).run

    output.string.gsub(CommandLine::Style::ESCAPE, "")
  end

  def launcher(typed, output, games:)
    CommandLine::Launcher.new(
      games, input: StringIO.new(typed.map { |text| "#{text}\n" }.join), output: output,
      window: -> { CommandLine::Window.new(161, 43) }
    )
  end

end
