require "json"

# Plays a game while keeping a record of it in a file, so that it can be repeated later.
#
# The first line has the seed, which decides the order of the cards and every roll of the
# die. Each line after that is a move, in the order that they were made. They are all
# JSON:
#
#   {"seed":123}
#   {"player":"USSR","instruction":"AddInfluence","arguments":{...},"text":"Add ..."}
#
# The +text+ is only there for people to read. It isn't used to repeat the game, so
# changing how moves are described doesn't matter to old records.
#
# A record has the secrets of both players, and the seed gives away everything that is
# still to come.

class GameRecord

  Invalid = Class.new(StandardError)

  # Arguments that aren't the same type in JSON.
  PLAYERS = %w(player influence)
  SYMBOLS = %w(card_action operation)

  attr_reader :game

  # Starts a new game. The +file+ should be empty, and open for writing. Without one, the
  # game isn't written down.

  def initialize(file = nil, seed: rand(2**32))
    @file = file
    @game = Game.new(rng: Random.new(seed))

    write seed: seed if file

    game.start
  end

  # Makes a move. It's written first, so if the game crashes then the record shows which
  # move did it. A move that isn't allowed is left out, as it doesn't change anything.

  def accept(move)
    if @file && game.engine.accepts?(move)
      write(**self.class.to_h(move), text: game.describe(move))
    end

    game.accept(move)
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

    first, *moves = lines.map.with_index(1) { |line, number| parse(line, number) }

    record = new(seed: first.fetch("seed"))

    moves.each.with_index(2) do |line, number|
      move = from_h(line)

      record.accept(move)

      unless move.executed?
        raise Invalid, "Line #{number} isn't allowed: #{line["text"]}"
      end
    end

    record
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

  private

  def write(**line)
    @file.puts JSON.generate(line)
    @file.flush
  end

end
