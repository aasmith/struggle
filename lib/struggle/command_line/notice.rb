module CommandLine

  # A screen with something to tell both players, and then lines from the log. Shows as
  # many of the latest ones as will fit.

  class Notice

    # The title and the prompt, with a line next to each of them.
    AROUND = 4

    # How many lines there's room for, starting with the first one. There's always one, even
    # if the window is too short for it.

    def self.count_first(lines, window:, style:)
      log = LogView.new(lines.reverse, style: style)

      [log.count_shown(window.width, window.height - AROUND), 1].max
    end

    attr_reader :hidden

    # Use +message+ to tell the players what was wrong with the last thing that they typed.

    def initialize(title, lines, prompt:, window:, style:, message: nil)
      @title   = title
      @prompt  = prompt
      @message = message
      @style   = style
      @width   = window.width

      height = window.height - AROUND
      log    = LogView.new(lines, style: style)

      @shown  = log.lines(@width, height)
      @hidden = lines.size - log.count_shown(@width, height)
    end

    def to_s
      [
        @style.apply(:heading, @title.ljust(@width)),
        hidden.zero? ? "" : @style.apply(:faint, "#{hidden} earlier lines"),
        *@shown, @message ? @style.apply(:warning, "#{@message}.") : "", "#{@prompt} > "
      ].join("\n")
    end

  end
end
