module CommandLine

  # A frame in the colour of a player, for a page that only they should see. Anything that
  # both players can look at doesn't have one.
  #
  # A short window only has the sides, as there are no lines to spare for the rest.

  class Frame

    # Shorter than this, and there are only sides.
    FULL_HEIGHT = 40

    # On each side: the frame, and then a space.
    SIDE = 2

    def initialize(player, window:, style:)
      @player = player
      @window = window
      @style  = style
    end

    # What is left for the page.

    def inside
      return @window unless sides?

      Window.new(@window.width - SIDE * 2, @window.height - (full? ? 2 : 0))
    end

    # Puts the frame around the page. The last line of the page is where the player types,
    # so the cursor goes back there afterwards.

    def around(page)
      return page.to_s unless sides?

      lines = page.to_s.split("\n")

      framed = lines.map { |line| "#{bar(" ")} #{Text.pad(line, inside.width)} #{bar(" ")}" }
      framed = [bar(title), *framed, bar(" " * @window.width)] if full?

      up     = full? ? "\e[A" : ""
      column = SIDE + Text.size(lines.last) + 1

      "#{framed.join("\n")}#{up}\e[#{column}G"
    end

    private

    # There's no point in a frame if the map doesn't fit inside it.

    def sides?
      @window.width >= Screen::WIDTH + SIDE * 2
    end

    def full?
      @window.height >= FULL_HEIGHT
    end

    def title
      "  #{@player} EYES ONLY".ljust(@window.width)
    end

    def bar(text)
      @style.control(@player, text)
    end

  end
end
