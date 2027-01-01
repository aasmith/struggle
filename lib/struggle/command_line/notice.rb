module CommandLine

  # A screen with something to tell both players, and then lines from the log. Shows as
  # many of the latest ones as will fit.

  class Notice

    attr_reader :hidden

    def initialize(title, lines, prompt:, window:, style:)
      @title  = title
      @prompt = prompt
      @style  = style
      @width  = window.width

      # Leaves room for the title and the prompt, with a line next to each of them.
      height = window.height - 4
      log    = LogView.new(lines, style: style)

      @shown  = log.lines(@width, height)
      @hidden = lines.size - log.count_shown(@width, height)
    end

    def to_s
      [
        @style.apply(:heading, @title.ljust(@width)),
        hidden.zero? ? "" : @style.apply(:faint, "#{hidden} earlier lines"),
        *@shown, "", "#{@prompt} > "
      ].join("\n")
    end

  end
end
