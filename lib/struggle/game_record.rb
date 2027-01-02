require "json"
require "zlib"

# Plays a game while keeping a record of it in a file, so that it can be repeated later.
#
# The first line has the seed, which decides the order of the cards and every roll of the
# die. After that there are two lines for each move, in the order that they were made: the
# move, and then a check of how the game was afterwards. They are all JSON:
#
#   {"version":1,"seed":123}
#   {"player":"USSR","instruction":"AddInfluence","arguments":{...},"text":"Add ..."}
#   {"check":{"score":0,"defcon":5,"influence":1234567,"cards":7654321}}
#   {"undo":"Add ...","seed":456}
#
# The last of these means that the move before it was undone. They can be repeated, to go
# back further. It only has a seed if the dice have to be different from then on. Nothing
# is ever removed, so a file has everything that happened.
#
# The +text+ is only there for people to read. It isn't used to repeat the game, so
# changing how moves are described doesn't matter to old records.
#
# A rule can be fixed while a game is half finished. Most of the time that makes no
# difference to it. The check shows if it did, as the game can't be continued when it has
# gone differently. The first records didn't have any checks. Those can be repeated for as
# long as every move is allowed.
#
# A record has the secrets of both players, and the seed gives away everything that is
# still to come.

class GameRecord

  # The version of the file, and not of the rules. Only raise it if the format changes so
  # much that older files can't be read any more, as none of them could be continued.

  VERSION = 1

  # Why a record can't be repeated. The message can give away a secret, such as which
  # headline was chosen. The +summary+ doesn't, so it can be shown to both players.

  class Invalid < StandardError

    attr_reader :summary

    def initialize(message, summary: nil)
      super(message)

      @summary = summary
    end

  end

  # Arguments that aren't the same type in JSON.
  PLAYERS = %w(player influence)
  SYMBOLS = %w(card_action operation)

  attr_reader :game

  # Every move that led to where the game is now, in order. They are in the same form as in
  # the file, each with its check. Doesn't have any that were undone.

  attr_reader :moves

  # Starts a new game. The +file+ should be empty, and open for writing. Without one, the
  # game isn't written down.

  def initialize(file = nil, seed: rand(2**32))
    @file  = file
    @seed  = seed
    @moves = []
    @game  = Game.new(rng: Random.new(seed))

    # Any new seeds, by how many moves there were when they began.
    @seeds = {}

    # How long the log was before the latest move.
    @log_size = 0

    write version: VERSION, seed: seed

    game.start
  end

  # What the log says about the latest move, and everything that it led to. Both players can
  # see this, unlike the move itself. It could be for a headline that is still a secret.

  def latest_lines
    game.game_log.lines.drop(@log_size)
  end

  # Makes a move. It's written first, so if the game crashes then the record shows which
  # move did it. A move that isn't allowed is left out, as it doesn't change anything.

  def accept(move)
    return game.accept(move) unless game.engine.accepts?(move)

    line = { **self.class.to_h(move), text: game.describe(move) }

    write(**line)

    @log_size = game.game_log.lines.size

    game.accept(move)

    write check: check

    # In the same form as if it had been read from the file.
    @moves << JSON.parse(JSON.generate({ **line, check: check }))
  end

  # Goes back to how the game was before the latest move. Returns that move, or nil if there
  # aren't any.
  #
  # The game starts again, and repeats all of the other moves. So +game+ isn't the same one
  # afterwards. The dice and the cards come from the seed, so they don't change.
  #
  # Use a new +seed+ if the players have seen what was rolled, as they would know what comes
  # next. It's for everything that is left to chance from then on. Cards that have already
  # been dealt or shuffled stay as they are.
  #
  # Nothing is removed from the file, as it has everything that happened. There's a line
  # after the move to say that it was undone.

  def undo(seed: nil)
    return if moves.empty?

    latest        = moves.last
    others, seeds = self.class.take_back(moves, @seeds, seed)

    record = self.class.repeat_moves(others, seed: @seed, seeds: seeds)

    write(**{ undo: latest["text"], seed: seed }.compact)

    @game, @moves, @seeds, @log_size =
      record.game, record.moves, record.seeds, record.log_size

    latest
  end

  # How the game is right now, to compare with when it's repeated. Only has what matters to
  # the players, so that changing how the game works inside doesn't make a difference.
  #
  # Don't change how any of these are worked out, as that would look like a difference in
  # every older game. Adding another one is fine.

  def check
    influence = game.countries.map do |country|
      [country.name, country.influence(US), country.influence(USSR)]
    end

    cards = [
      *[US, USSR].map { |player| game.hand(player) }, game.discards, game.removed
    ]

    {
      "score"     => game.victory_track.score,
      "defcon"    => game.defcon.value,
      "influence" => checksum(influence.sort_by(&:first)),
      "cards"     => checksum(cards.map { |pile| pile.map(&:ref).sort })
    }
  end

  # Plays a game again from its record, which doesn't have to be finished. Returns the
  # game.

  def self.replay(file)
    repeat(complete_lines(file)).game
  end

  # Carries on with a game. Repeats what's in the +file+, and then adds the next moves to
  # the end of it. It has to be open for reading and writing.
  #
  # A line that was never completely written is removed, or the next move would be on the
  # same line. Nothing is changed if the game can't be repeated.

  def self.continue(file)
    lines  = complete_lines(file)
    record = repeat(lines)

    file.truncate lines.sum(&:bytesize)
    file.seek 0, IO::SEEK_END

    record.write_to file
    record
  end

  # Every line ends with a newline. If the last one doesn't, then it was never completely
  # written, and the move wasn't made.

  def self.complete_lines(file)
    file.each_line.select { |line| line.end_with?("\n") }
  end

  # Makes all of the moves again. They aren't written down, as they already are.

  def self.repeat(lines)
    raise Invalid, "There is no game here" if lines.empty?

    first, *rest = lines.map.with_index(1) { |line, number| parse(line, number) }

    check_version first

    moves, seeds = current_moves(rest)

    repeat_moves moves, seed: first.fetch("seed"), seeds: seeds
  end

  # Puts each move together with its check, if it has one. Leaves out any move that was
  # undone, so it makes no difference if it isn't allowed any more. Also returns the new
  # seeds.

  def self.current_moves(lines)
    moves, seeds = [], {}

    lines.each do |line|
      if line.key?("undo")
        moves, seeds = take_back(moves, seeds, line["seed"])
      elsif line.key?("check")
        moves.last.merge! line
      else
        moves << line
      end
    end

    [moves, seeds]
  end

  # The moves and seeds without the latest move. If there was a new seed after that move,
  # then it's still the one to use. Everybody has already seen what the one before it does.

  def self.take_back(moves, seeds, seed)
    count = moves.size - 1
    seed  = seed || seeds[moves.size]

    seeds = seeds.select { |start, _| start <= count }
    seeds = { **seeds, count => seed } if seed

    [moves.first(count), seeds]
  end

  def self.repeat_moves(moves, seed:, seeds:)
    record = new(seed: seed)
    record.start_seed seeds[0]

    moves.each.with_index(1) do |line, number|
      record.repeat_move line, number
      record.start_seed seeds[number]
    end

    record
  end

  # Uses a new seed from now on, if there is one. Anything that is still unfinished uses the
  # old one, such as dealing the first cards.

  def start_seed(seed)
    return unless seed

    game.hint
    game.reseed seed

    @seeds[moves.size] = seed
  end

  # Makes one of the moves again, and compares the game with how it was the first time. A
  # move that crashed the game doesn't have a check.

  def repeat_move(line, number)
    move = self.class.from_h(line)
    turn = game.turn.number

    game.hint

    @log_size = game.game_log.lines.size

    game.accept move

    @moves << line

    problem =
      if !move.executed?
        "isn't allowed"
      elsif line.key?("check") && differences(line["check"]).any?
        "goes differently"
      end

    return unless problem

    when_it_was = turn ? "in turn #{turn}" : "before turn 1"

    raise Invalid.new(
      "Move #{number} #{problem}: #{line["text"]}",
      summary: "move #{number}, by the #{move.player} #{when_it_was}, #{problem} now"
    )
  end

  # The names of anything that isn't the same as in the check.

  def differences(expected)
    actual = check

    expected.keys.reject { |name| expected[name] == actual[name] }
  end

  # The first records that were kept didn't have a version, and are the same as version 1.

  def self.check_version(line)
    version = line.fetch("version", 1)

    return if version == VERSION

    raise Invalid.new(
      "The file is version #{version}, and this can only read version #{VERSION}",
      summary: "it was saved by another version"
    )
  end

  def self.parse(line, number)
    JSON.parse(line)
  rescue JSON::ParserError
    raise Invalid, "Line #{number} can't be read"
  end

  # Writes down every move from now on.

  def write_to(file)
    @file = file
  end

  # What has to be written down to be able to make the move again. That's only what the
  # instruction was created with, as the game sets everything else.

  def self.to_h(move)
    instruction = move.instruction

    required = instruction.class.instance_method(:initialize).parameters.
      filter_map { |type, name| name if type == :keyreq }

    name = instruction.class.name.
      sub(/\A(Instructions|Events::CardEvents)::/, "")

    {
      player:      move.player,
      instruction: name,
      arguments:   required.to_h { |name| [name, instruction.send(name)] }
    }
  end

  # The opposite of +to_h+, after it has been through JSON.

  def self.from_h(line)
    arguments = line.fetch("arguments").to_h do |name, value|
      value = player(value)  if PLAYERS.include?(name)
      value = value.to_sym   if SYMBOLS.include?(name)

      [name.to_sym, value]
    end

    Move.new(
      player:      player(line.fetch("player")),
      instruction: instruction_class(line.fetch("instruction")).new(**arguments)
    )
  end

  def self.player(name)
    { "US" => US, "USSR" => USSR }.fetch(name)
  end

  # Finds the class with this name. It has to be an instruction, so that a record can't be
  # used to run anything else.

  def self.instruction_class(name)
    [Instructions, Events::CardEvents].each do |namespace|
      found = namespace.const_get(name, false)

      return found if Class === found && found < Instruction

    rescue NameError
      # Might be in the other one.
    end

    raise Invalid, "#{name.inspect} isn't an instruction"
  end

  protected

  attr_reader :log_size, :seeds

  private

  def write(**line)
    return unless @file

    @file.puts JSON.generate(line)
    @file.flush
  end

  # Short, and the same every time. Goes through JSON so that the numbers and names can't
  # run into each other.

  def checksum(value)
    Zlib.crc32(JSON.generate(value))
  end

end
