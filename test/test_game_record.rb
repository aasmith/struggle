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
      { "version" => GameRecord::VERSION, "seed" => 123 },
      {
        "player"      => "USSR",
        "instruction" => "AddInfluence",
        "arguments"   => {
          "influence" => "USSR", "amount" => 6, "country_name" => "Poland"
        },
        "text" => "Add 6 influence to Poland"
      },
      { "check" => @record.check }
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

      assert_equal 3, File.readlines(file.path).size
    end
  end

  # The game still says why it was rejected.
  def test_rejected_move_is_left_out
    start_action_round @record.game, US, holding: %w(Nato)

    move = Move.new(player: US, instruction: play_card(US, "Nato", EVENT))

    @record.accept move

    assert_match(/NATO needs the event of/, move.rejected_because)
    assert_equal 1, lines.size
    assert_empty @record.moves
  end

  # So that the record shows what went wrong. There's nothing to check afterwards.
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

    assert_equal "Move 1 isn't allowed: Attempt a coup in Iran", error.message
    assert_equal "move 1, by the USSR before turn 1, isn't allowed now", error.summary
  end

  def test_record_that_can_not_be_read
    error = assert_raises(GameRecord::Invalid) { GameRecord.replay(StringIO.new) }

    assert_equal "There is no game here", error.message

    @file.puts "junk"

    error = assert_raises(GameRecord::Invalid) { replay }

    assert_equal "Line 2 can't be read", error.message
  end

  ## Checking that a game still goes in the same way

  # Such as after a rule was fixed. Changing the check is the same as changing the rule, as
  # either way they don't match any more.
  def test_game_that_goes_differently
    accept USSR, add_influence(USSR, "Poland", 2)
    accept USSR, add_influence(USSR, "Poland", 4)
    accept US,   add_influence(US, "Italy", 7)

    %w(score defcon influence cards).each do |name|
      changed = lines
      changed[4]["check"][name] += 1

      file = StringIO.new(changed.map { |line| JSON.generate(line) + "\n" }.join)

      [:replay, :continue].each do |method|
        file.rewind

        error = assert_raises(GameRecord::Invalid) { GameRecord.send(method, file) }

        assert_equal "Move 2 goes differently: Add 4 influence to Poland", error.message

        assert_equal "move 2, by the USSR before turn 1, goes differently now",
          error.summary
      end
    end
  end

  # The summary is for both players, so it can't say which headline it was.
  def test_says_when_it_went_differently
    accept USSR, add_influence(USSR, "Poland", 6)
    accept US,   add_influence(US, "Italy", 7)

    headline = @record.game.hand(USSR).first

    accept USSR, Instructions::ChooseHeadline.new(player: USSR, card_ref: headline.ref)

    changed = lines
    changed.last["check"]["cards"] += 1

    file  = StringIO.new(changed.map { |line| JSON.generate(line) + "\n" }.join)
    error = assert_raises(GameRecord::Invalid) { GameRecord.replay(file) }

    assert_equal "Move 3 goes differently: Headline #{headline.name}", error.message
    assert_equal "move 3, by the USSR in turn 1, goes differently now", error.summary
  end

  # There isn't another move after it to show that something is wrong.
  def test_last_move_is_checked
    accept USSR, add_influence(USSR, "Poland", 6)

    changed = lines
    changed[2]["check"]["defcon"] = 4

    file = StringIO.new(changed.map { |line| JSON.generate(line) + "\n" }.join)

    assert_raises(GameRecord::Invalid) { GameRecord.replay(file) }
  end

  # The first games that were saved don't have any, or a version. The same goes for the last
  # move, if it crashed the game.
  def test_game_without_checks
    accept USSR, add_influence(USSR, "Poland", 6)
    accept US,   add_influence(US, "Italy", 7)

    old = lines.reject { |line| line.key?("check") }
    old.first.delete "version"

    file = StringIO.new(old.map { |line| JSON.generate(line) + "\n" }.join)

    # The ones that are made from now on are checked.
    @record = GameRecord.continue(file)
    headline = @record.game.hand(USSR).first.ref

    accept USSR, Instructions::ChooseHeadline.new(player: USSR, card_ref: headline)

    assert_equal [false, false, false, false, true],
      file.string.lines.map { |line| JSON.parse(line).key?("check") }

    file.rewind
    assert_influence GameRecord.replay(file), "Italy", us: 7
  end

  def test_check_notices_what_matters
    game     = @record.game
    previous = @record.check

    give_cards game, US, "Fidel", "Nato"
    game.discards << game.cards.find_by_ref("Blockade")

    {
      "score"     => -> { game.victory_track.award(US, 1) },
      "defcon"    => -> { game.defcon.set(3) },
      "influence" => -> { game.countries.find("Poland").add_influence(US, 1) },
      "cards"     => -> { game.hands.remove(US, game.cards.find_by_ref("Nato")) }
    }.each do |name, change|
      previous = @record.check
      change.call

      assert_equal [name], @record.differences(previous)
    end

    # It matters where the influence is, and whose it is, and not only how much.
    previous = @record.check
    game.countries.find("Poland").remove_influence(US, 1)
    game.countries.find("Hungary").add_influence(US, 1)

    assert_equal %w(influence), @record.differences(previous)

    # The same for cards. Fidel has been removed from the game, and not just discarded.
    fidel = game.cards.find_by_ref("Fidel")
    game.hands.remove US, fidel
    game.discards << fidel

    previous = @record.check
    game.discards.delete fidel
    game.removed << fidel

    assert_equal %w(cards), @record.differences(previous)
  end

  # Not the order of the cards in a pile, for example.
  def test_check_ignores_everything_else
    game = @record.game

    before = [%w(Fidel Nato), %w(Nato Fidel)].map do |card_refs|
      game.discards.clear
      card_refs.each { |ref| game.discards << game.cards.find_by_ref(ref) }

      @record.check
    end

    assert_equal(*before)

    game.game_log.write "Something else"

    assert_equal before.last, @record.check
  end

  # These are never allowed to change, or every older game would seem to go differently.
  def test_check_is_always_worked_out_in_the_same_way
    game = @record.game

    give_cards game, US, "Fidel", "Nato"
    game.discards << game.cards.find_by_ref("Blockade")
    game.removed  << game.cards.find_by_ref("Nasser")
    game.countries.find("Poland").add_influence(USSR, 3)
    game.victory_track.award USSR, 4

    assert_equal(
      {
        "score" => -4, "defcon" => 5, "influence" => 2_959_243_773,
        "cards" => 4_294_125_275
      },
      @record.check
    )
  end

  # None of them can be read, so it doesn't try.
  def test_other_versions_are_rejected
    accept USSR, add_influence(USSR, "Poland", 6)

    version = GameRecord::VERSION

    [version - 1, version + 1].each do |other|
      file = StringIO.new(
        @file.string.sub(%("version":#{version}), %("version":#{other}))
      )

      [:replay, :continue].each do |method|
        file.rewind

        error = assert_raises(GameRecord::Invalid) { GameRecord.send(method, file) }

        assert_equal "The file is version #{other}, and this can only read version " \
          "#{version}", error.message

        assert_equal "it was saved by another version", error.summary
      end
    end
  end

  ## Going back a move

  def test_undo
    accept USSR, add_influence(USSR, "Poland", 4)

    before = [@record.check, @record.game.game_log.lines]

    accept USSR, add_influence(USSR, "Hungary", 2)

    assert_equal "Add 2 influence to Hungary", @record.undo["text"]

    assert_equal before, [@record.check, @record.game.game_log.lines]
    assert_equal USSR, @record.game.hint.player

    # Nothing is removed from the file. The move is still there, and then it's undone.
    assert_equal [nil, "Add 4 influence to Poland", nil, "Add 2 influence to Hungary", nil],
      lines.map { |line| line["text"] }.first(5)

    assert_equal({ "undo" => "Add 2 influence to Hungary" }, lines.last)
  end

  # Otherwise everybody would know what the next roll is going to be.
  def test_undo_with_a_new_seed
    accept USSR, add_influence(USSR, "Poland", 6)

    hands = [US, USSR].map { |player| @record.game.hand(player).map(&:ref) }

    accept US, add_influence(US, "Italy", 7)

    @record.undo seed: 5

    assert_equal({ "undo" => "Add 7 influence to Italy", "seed" => 5 }, lines.last)

    # It's only for what comes next. Nobody is dealt different cards.
    assert_equal hands, [US, USSR].map { |player| @record.game.hand(player).map(&:ref) }

    rolls = next_rolls(@record.game)

    die = Die.new(Random.new(5))

    assert_equal Array.new(5) { die.roll }, rolls

    [replay, continue.game].each { |game| assert_equal rolls, next_rolls(game) }

    # These are the real ones.
    assert_equal rolls, Array.new(5) { @record.game.die.roll }
  end

  # The deck is shuffled again when there are new cards, and some are picked at random.
  def test_new_seed_is_for_everything_that_is_left_to_chance
    accept USSR, add_influence(USSR, "Poland", 6)
    @record.undo seed: 5

    game = @record.game
    same = Random.new(5)

    assert_equal same, game.rng

    deck = Deck.new(same)
    deck.add (1..20).to_a
    game.deck.draw until game.deck.empty?
    game.deck.add (1..20).to_a

    assert_equal Array.new(20) { deck.draw }, Array.new(20) { game.deck.draw }
  end

  # Going back further must not bring back the dice that everybody knows about.
  def test_new_seed_stays_when_more_is_undone
    accept USSR, add_influence(USSR, "Poland", 2)
    accept USSR, add_influence(USSR, "Poland", 2)
    accept USSR, add_influence(USSR, "Poland", 1)

    @record.undo seed: 5

    rolls = next_rolls(@record.game)

    # Taking back the very next move.
    accept USSR, add_influence(USSR, "Poland", 1)
    @record.undo

    assert_equal rolls, next_rolls(@record.game)

    2.times do
      @record.undo

      assert_equal rolls, next_rolls(@record.game)
      assert_equal rolls, next_rolls(replay)
    end

    # It also stays for the moves after it, and if one of those is undone.
    accept USSR, add_influence(USSR, "Hungary", 2)
    assert_equal rolls, next_rolls(@record.game)

    accept USSR, add_influence(USSR, "Hungary", 1)
    @record.undo

    assert_equal rolls, next_rolls(@record.game)
    assert_equal rolls, next_rolls(replay)

    @record.undo seed: 6

    refute_equal rolls, next_rolls(@record.game)
    assert_equal next_rolls(@record.game), next_rolls(replay)
  end

  # Without using any of them up.
  def next_rolls(game)
    die = Die.new(game.rng.dup)

    Array.new(5) { die.roll }
  end

  # The same words as in the log, as the move itself could be a secret.
  def test_lines_about_the_latest_move
    accept USSR, add_influence(USSR, "Poland", 6)

    assert_equal 1, @record.latest_lines.size
    assert_match(/6 USSR influence added -> Poland/, @record.latest_lines.first)

    accept US,   add_influence(US, "Italy", 7)
    accept USSR, headline(USSR)

    assert_equal ["USSR has chosen a headline"], @record.latest_lines

    [@record, continue].each do |record|
      record.undo

      assert_match(/7 +US influence added -> Italy/, record.latest_lines.first)

      record.undo

      assert_equal 1, record.latest_lines.size
      assert_match(/Poland/, record.latest_lines.first)
    end
  end

  def test_undo_everything
    accept USSR, add_influence(USSR, "Poland", 6)
    accept US,   add_influence(US, "Italy", 7)

    assert_equal ["Add 7 influence to Italy", "Add 6 influence to Poland"],
      2.times.map { @record.undo["text"] }

    written = lines.size

    assert_nil @record.undo, "There should be nothing left"
    assert_equal written, lines.size

    assert_influence @record.game, "Poland"
    assert_equal [], @record.moves
  end

  # The dice and the cards come from the seed, so they are the same as they were.
  def test_undone_game_carries_on_in_the_same_way
    accept USSR, add_influence(USSR, "Poland", 6)
    accept US,   add_influence(US, "Italy", 7)

    expected = [@record.check, @record.game.rng.dup.rand]

    accept USSR, headline(USSR)
    accept US,   headline(US)

    2.times { @record.undo }

    assert_equal expected, [@record.check, @record.game.rng.dup.rand]
  end

  def test_different_move_after_an_undo
    accept USSR, add_influence(USSR, "Poland", 6)
    @record.undo
    accept USSR, add_influence(USSR, "Hungary", 6)

    assert_equal ["Add 6 influence to Hungary"], @record.moves.map { |move| move["text"] }

    [replay, continue.game].each do |game|
      assert_influence game, "Poland"
      assert_influence game, "Hungary", ussr: 6
    end
  end

  # A move that was made before the game was continued can be undone as well.
  def test_undo_after_continuing
    accept USSR, add_influence(USSR, "Poland", 6)
    accept US,   add_influence(US, "Italy", 7)

    @record = continue

    assert_equal "Add 7 influence to Italy", @record.undo["text"]
    assert_equal "Add 6 influence to Poland", continue.undo["text"]

    assert_influence replay, "Poland"
  end

  # It was never made.
  def test_rejected_move_is_not_undone
    accept USSR, add_influence(USSR, "Poland", 4)
    accept USSR, add_influence(USSR, "Italy", 2)

    assert_equal "Add 4 influence to Poland", @record.undo["text"]
  end

  # It doesn't matter if a rule about it has changed since.
  def test_move_that_was_undone_is_not_checked
    write_move "instruction" => "Coup",
      "arguments" => { "player" => "USSR", "country_name" => "Iran" },
      "text" => "Attempt a coup in Iran"

    assert_raises(GameRecord::Invalid) { replay }

    @file.puts JSON.generate("undo" => "Attempt a coup in Iran")

    assert_equal USSR, replay.hint.player
  end

  # Random moves, with some of them undone. It should end up in the same way as a game that
  # only ever had the other ones.
  def test_undo_in_a_whole_game
    random = Random.new(3)
    undone = 0

    while move = random_move(@record.game, random)
      @record.accept move

      next unless random.rand(8).zero?

      random.rand(1..3).times { undone += 1 if @record.undo }
    end

    assert_operator undone, :>, 10

    plain = GameRecord.new(StringIO.new, seed: 123)

    @record.moves.each { |line| plain.accept GameRecord.from_h(line) }

    [@record.game, replay].each do |game|
      assert_equal plain.game.game_log.lines, game.game_log.lines
      assert_equal plain.game.victory.reason, game.victory.reason
    end
  end

  # As above, but with a new seed for some of them.
  def test_new_seeds_in_a_whole_game
    random = Random.new(4)
    seeds  = 0

    while move = random_move(@record.game, random)
      @record.accept move

      next unless random.rand(8).zero?

      random.rand(1..3).times do
        seed = random.rand(2).zero? ? random.rand(1000) : nil

        seeds += 1 if @record.undo(seed: seed) && seed
      end
    end

    assert_operator seeds, :>, 5

    [replay, continue.game].each do |game|
      assert_equal @record.game.game_log.lines, game.game_log.lines
      assert_equal @record.game.rng, game.rng
    end
  end

  # Nothing should change if it isn't possible to get back to where it was.
  def test_undo_that_goes_wrong
    accept USSR, add_influence(USSR, "Poland", 4)
    accept USSR, add_influence(USSR, "Hungary", 2)

    @record.moves.first["check"]["score"] = 5

    before = [@record.game, @record.moves.size, lines.size]

    assert_raises(GameRecord::Invalid) { @record.undo }

    assert_equal before, [@record.game, @record.moves.size, lines.size]
  end

  def headline(player)
    Instructions::ChooseHeadline.new(
      player: player, card_ref: @record.game.hand(player).first.ref
    )
  end

  def continue
    @file.rewind
    GameRecord.continue(@file)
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

      assert_equal 5, file.readlines.size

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
