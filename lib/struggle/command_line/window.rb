require "io/console"

module CommandLine

  # The size of the terminal. It can change at any time, so ask again for every screen.

  Window = Struct.new(:width, :height) do

    def self.current
      height, width = IO.console&.winsize

      # When there isn't a terminal, or it doesn't know.
      return new(148, 39) if width.nil? || width.zero?

      new(width, height)
    end

  end
end
