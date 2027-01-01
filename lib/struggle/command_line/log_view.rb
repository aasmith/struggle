module CommandLine

  # Shows the latest lines from the log, as many as will fit. What a player decided is in
  # their colour, as the lines below it are what that led to.

  class LogView

    DECISION = /\A\s*(USSR|US): /

    def initialize(lines, style:)
      @lines = lines
      @style = style
    end

    # A long line is never cut in half, so there might be a bit of room left.

    def lines(width, height)
      fitting(width, height).flatten
    end

    # How many lines of the log that is.

    def count_shown(width, height)
      fitting(width, height).size
    end

    private

    def fitting(width, height)
      shown = []

      @lines.reverse_each do |line|
        parts = Text.wrap(line.strip, width).map { |part| colour(line, part) }

        break if shown.sum(&:size) + parts.size > height

        shown.unshift parts
      end

      shown
    end

    def colour(line, part)
      return part unless line =~ DECISION

      @style.player($1 == "US" ? US : USSR, part)
    end

  end
end
