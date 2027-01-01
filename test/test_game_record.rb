require "helper"
require "every_instruction"
require "stringio"
require "tempfile"

class GameRecordTest < Struggle::Test

  def setup
    @file   = StringIO.new
    @record = GameRecord.new(@file, seed: 123)
  end

  def test_has_the_seed_and_then_every_move
    accept USSR, add_influence(USSR, "Poland", 6)

    assert_equal [
      { "seed" => 123 },
      {
        "player"      => "USSR",
        "instruction" => "AddInfluence",
        "arguments"   => {
          "influence" => "USSR", "amount" => 6, "country_name" => "Poland"
        },
        "text" => "Add 6 influence to Poland"
      }
    ], lines
  end

  def test_seed_is_different_every_time
    seeds = 2.times.map { GameRecord.new(StringIO.new).game.rng.seed }

    refute_equal(*seeds)
  end

  # Otherwise the last few moves would be missing after a crash.
  def test_every_line_is_saved_straight_away
    Tempfile.create("record") do |file|
      @record = GameRecord.new(file, seed: 123)

      accept USSR, add_influence(USSR, "Poland", 6)

      assert_equal 2, File.readlines(file.path).size
    end
  end

  def test_rejected_move_is_left_out
    accept USSR, add_influence(USSR, "Italy", 6)

    assert_equal 1, lines.size
  end

  # So that the record shows what went wrong.
  def test_move_is_written_before_it_is_made
    @record.game.define_singleton_method(:accept) { |_| raise "Crash!" }

    assert_raises(RuntimeError) do
      accept USSR, add_influence(USSR, "Poland", 6)
    end

    assert_equal 2, lines.size
  end

  def test_every_kind_of_move_can_be_read_back
    game  = @record.game
    every = EveryInstruction.new(game)

    instructions = [
      *every.fixed(US), add_influence(US, "Italy"), remove_influence(US, "Italy"),
      Instructions::RelocateInfluence.new(
        influence: US, amount: 1, from: "Italy", to: "France"
      )
    ]

    instructions.uniq(&:class).each do |instruction|
      written = Move.new(player: US, instruction: instruction)

      # Goes through JSON, as it would in a file.
      line = JSON.parse(JSON.generate(GameRecord.to_h(written)))
      read = GameRecord.from_h(line)

      read.fill_in_player

      assert_equal US, read.player
      assert_equal every.parts(instruction, US), every.parts(read.instruction, US)
    end
  end

  # The USSR chooses, but it's the US who is discarding.
  def test_move_that_happens_to_the_other_player
    line = GameRecord.to_h(
      Move.new(player: USSR, instruction: discard(US, "Fidel"))
    )

    move = GameRecord.from_h(JSON.parse(JSON.generate(line)))

    assert_equal USSR, move.player
    assert_equal US,   move.instruction.player
  end

  ## Replaying a game

  def test_replayed_game_is_the_same
    (1..3).each do |seed|
      file   = StringIO.new
      record = GameRecord.new(file, seed: seed)
      random = Random.new(seed)

      while move = random_move(record.game, random)
        record.accept move
      end

      assert record.game.victory.reason, "Should have played until the end"

      file.rewind
      replayed = GameRecord.replay(file)

      assert_equal record.game.game_log.lines, replayed.game_log.lines
      assert_equal record.game.victory.winner, replayed.victory.winner

      [US, USSR].each do |player|
        assert_equal record.game.hand(player).map(&:ref),
          replayed.hand(player).map(&:ref)
      end
    end
  end

  def test_game_that_is_not_finished_can_be_replayed
    accept USSR, add_influence(USSR, "Poland", 6)

    game = replay

    assert_influence game, "Poland", ussr: 6
    assert_equal US, game.hint.player
  end

  # The move was never made if it was only half written.
  def test_incomplete_line_at_the_end_is_ignored
    accept USSR, add_influence(USSR, "Poland", 6)

    @file.write '{"player":"US","instr'

    assert_influence replay, "Poland", ussr: 6
  end

  def test_move_that_is_not_allowed
    write_move "instruction" => "Coup",
      "arguments" => { "player" => "USSR", "country_name" => "Iran" },
      "text" => "Attempt a coup in Iran"

    error = assert_raises(GameRecord::Invalid) { replay }

    assert_equal "Line 2 isn't allowed: Attempt a coup in Iran", error.message
  end

  def test_record_that_can_not_be_read
    error = assert_raises(GameRecord::Invalid) { GameRecord.replay(StringIO.new) }

    assert_equal "There is no game here", error.message

    @file.puts "junk"

    error = assert_raises(GameRecord::Invalid) { replay }

    assert_equal "Line 2 can't be read", error.message
  end

  ## Continuing a game

  # It makes no difference to a game if it's interrupted, even lots of times.
  def test_continued_game_is_the_same
    whole  = StringIO.new
    pieces = StringIO.new

    record = GameRecord.new(whole,  seed: 2)
    broken = GameRecord.new(pieces, seed: 2)
    random = Random.new(2)

    while move = random_move(record.game, random)
      again = GameRecord.from_h(JSON.parse(JSON.generate(GameRecord.to_h(move))))

      record.accept move
      broken.accept again

      next unless random.rand(10).zero?

      pieces.rewind
      broken = GameRecord.continue(pieces)
    end

    assert record.game.victory.reason, "Should have played until the end"

    assert_equal whole.string, pieces.string
    assert_equal record.game.game_log.lines, broken.game.game_log.lines
  end

  # The next move would otherwise be on the same line, and neither could be read. The
  # names of some cards have characters that are more than one byte.
  def test_incomplete_line_is_removed_before_continuing
    Tempfile.create("record") do |file|
      @record = GameRecord.new(file, seed: 123)

      accept USSR, add_influence(USSR, "Poland", 6)

      file.write '{"player":"US","text":"Headline “Lone Gun'
      file.rewind

      @record = GameRecord.continue(file)

      accept US, add_influence(US, "Italy", 7)

      file.rewind

      assert_equal 3, file.readlines.size

      file.rewind
      assert_influence GameRecord.replay(file), "Italy", us: 7
    end
  end

  # It might still be possible with an older version of the game.
  def test_record_is_left_alone_if_it_can_not_be_repeated
    write_move "instruction" => "Coup",
      "arguments" => { "player" => "USSR", "country_name" => "Iran" },
      "text" => "Attempt a coup in Iran"

    @file.write "{"

    before = @file.string.dup

    @file.rewind
    assert_raises(GameRecord::Invalid) { GameRecord.continue(@file) }

    assert_equal before, @file.string
  end

  # A record only ever names an instruction. Anything else could be dangerous.
  def test_something_that_is_not_an_instruction
    [
      "Kernel", "File", "Fidel::File", "Nonsense", "game", "",

      # These are part of a card, but not something that a player does.
      "CubanMissileCrisis::Crisis", "StarWars::DiscardedEventChoice"
    ].each do |name|
      setup
      write_move "instruction" => name, "arguments" => {}, "text" => ""

      error = assert_raises(GameRecord::Invalid) { replay }

      assert_equal "#{name.inspect} isn't an instruction", error.message
    end
  end

  # Faster than working out all of the legal moves. Nil once the game is over.
  def random_move(game, random)
    game.possible_moves.shuffle(random: random).
      find { |move| game.engine.accepts?(move) }
  end

  def accept(player, instruction)
    @record.accept Move.new(player: player, instruction: instruction)
  end

  def write_move(line)
    @file.puts JSON.generate("player" => "USSR", **line)
  end

  def replay
    @file.rewind
    GameRecord.replay(@file)
  end

  def lines
    @file.string.lines.map { |line| JSON.parse(line) }
  end

end
