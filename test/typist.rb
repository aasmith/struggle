require "stringio"

# Plays a whole game from the command line by typing random answers, some of which don't
# make any sense. Use it as the input of a CommandLine::Session, with +output+ as the
# output. It reads each screen before typing anything, and gives it to the block to check.

class Typist

  Stuck = Class.new(StandardError)

  MAX_ANSWERS = 20_000

  NONSENSE = ["", "junk 7", "0", "-1", "99", "x9", ",", "1 2 3", "3z", "italy to", "b",
              "log", "map", "effects", "hand", "card", "card 1", "card nato", "undo", "undo",
              "?", "1", "2"]

  attr_accessor :session
  attr_reader   :output

  def initialize(seed, &check)
    @rng    = Random.new(seed)
    @check  = check
    @output = StringIO.new
    @typed  = []
  end

  def gets
    screen = output.string.split(CommandLine::Session::CLEAR).last.
      gsub(CommandLine::Style::ESCAPE, "")

    output.truncate 0
    output.rewind

    @check.call screen

    raise Stuck, "#{@typed.last(20)}\n#{screen}" if @typed.size > MAX_ANSWERS

    @typed << answer(screen)

    "#{@typed.last}\n"
  end

  # Is this something to read, which then waits? Otherwise there's a question at the bottom.
  # There can be a frame around either of them.

  def self.waiting?(screen)
    screen.lines.last(2).any? { |line| line =~ /\A *Press return .* > / }
  end

  def answer(screen)
    return %w(y n).sample(random: @rng) if screen.lines.last.start_with?("Type y to take")

    if screen.lines.last.start_with?("If you both agree")
      return %w(agree n).sample(random: @rng)
    end

    # Can also take back a move while the keyboard is being passed.
    if Typist.waiting?(screen)
      return @rng.rand(10).zero? ? "undo" : "b"
    end

    return NONSENSE.sample(random: @rng) if @rng.rand(12).zero?

    answer_to(session.question)
  end

  def answer_to(question)
    case question
    when CommandLine::ConfirmQuestion
      "y"
    when CommandLine::CountryQuestion
      countries(question)
    when CommandLine::RelocationQuestion
      to = session.game.countries.map(&:name).sample(random: @rng)

      ["#{question.countries.sample(random: @rng)} to #{to}", "pass"].
        sample(random: @rng)
    when CommandLine::CardQuestion
      numbers = CommandLine::Hand.shown_to(session.game.hint.player, session.game).
        map(&:numbers).reduce(:merge).values_at(*question.card_refs)

      [*numbers, *question.choices.keys].sample(random: @rng)
    else
      (question.choices.keys - ["b"]).sample(random: @rng)
    end
  end

  # One to three countries, and sometimes how much influence.

  def countries(question)
    extra = question.choices.keys - ["b"]

    return extra.sample(random: @rng) if extra.any? && @rng.rand(6).zero?

    question.countries.sample(@rng.rand(1..3), random: @rng).
      map { |name| @rng.rand(3).zero? ? "#{name} #{@rng.rand(4)}" : name }.
      join(", ")
  end

end
