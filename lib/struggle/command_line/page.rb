module CommandLine

  # Everything that a player sees while they decide: the game, their hand, what happened
  # lately, and the question at the very bottom. Uses whatever room there is in the window.
  #
  # Has the player's cards, so their opponent shouldn't be looking.

  class Page

    # Narrower than this, and the log isn't worth putting next to the map.
    LOG_WIDTH = 40

    # How much of the log there has to be room for, before there are any empty lines.
    LOG_HEIGHT = 3

    # Shorter than this, and there's no room for empty lines in the map. Depends on the
    # window and not on what's in it, so that countries don't move around.
    TIGHT = 38

    # How much to leave for the prompt and for typing, when they are on the same line as the
    # question.
    TYPING = 33

    GAP = "   "

    # Use +message+ to tell the player what was wrong with their last answer.

    def initialize(game, question, window:, style:, message: nil)
      @game     = game
      @question = question
      @window   = window
      @style    = style
      @message  = message
      @player   = game.hint.player
    end

    def to_s
      (wide? ? beside : below).join("\n")
    end

    private

    # Is there room for the log next to the map?

    def wide?
      @window.width >= Screen::WIDTH + GAP.size + LOG_WIDTH
    end

    def beside
      bottom = ["", *question, prompt]
      left  = [*screen.to_s.split("\n"), "", *hands(Screen::WIDTH)]
      height = [left.size, @window.height - bottom.size].max
      width  = @window.width - Screen::WIDTH - GAP.size
      right  = [heading("LATEST".ljust(width)), *log(width, height - 1)]

      lines = Array.new(height) do |i|
        (Text.pad(left[i].to_s, Screen::WIDTH) + GAP + right[i].to_s).rstrip
      end

      [*lines, *bottom]
    end

    # The log gets whatever is left, which matters more than empty lines do. If there still
    # isn't enough room, then what is written on a card that has been chosen matters more
    # than the rest of the hand, or the events. Otherwise everything is squeezed together.
    #
    # As a last resort the map is left out. That only happens in a short window, when there
    # are a lot of discards to choose from.

    def below
      hands  = hands(@window.width)
      events = screen.in_play.lines
      short  = screen.in_play.short_lines
      bottom = [*question, prompt]

      about_card = [[short, with_prompt(question), 0], [[], with_prompt(question), 0]]

      [
        [["", *events, "", *hands, ""], ["", *bottom], LOG_HEIGHT],
        [[*events, *hands], bottom, 0],
        *(about_card if description.any?),
        [[*short, *hands], squeezed, 0]
      ].each do |top, bottom, minimum|
        spare = @window.height - screen.map.size - top.size - bottom.size

        return [*screen.map, *top, *latest(spare), *bottom] if spare >= minimum
      end

      [*events, *hands, *question, %(Type "map" to see the map), prompt]
    end

    # The commands aren't on the screen, so this is a reminder of how to find them. Looks
    # the same as one of the choices.

    def prompt
      "#{@style.apply(:bold, "?")} for help > "
    end

    # The question and the choices, next to each other.

    def squeezed
      width = @window.width - TYPING

      items = [*title, *choices].flat_map do |item|
        Text.size(item) > width ? Text.wrap(item, width) : [item]
      end

      with_prompt Text.flow(items, width, gap: GAP)
    end

    # Puts the prompt at the end of the last line, instead of on its own.

    def with_prompt(lines)
      *lines, last = lines

      [*lines, last + GAP + prompt]
    end

    def latest(height)
      lines = log(@window.width - Hand::TITLE, height)

      Text.with_title(heading("LATEST   "), lines, Hand::TITLE)
    end

    def screen
      @screen ||= Screen.new(
        @game, style: @style, targets: @question.countries,
        tight: @window.height < TIGHT, width: wide? ? Screen::WIDTH : @window.width
      )
    end

    def hands(width)
      usable = @question.card_refs unless @question.card_refs.empty?

      Hand.shown_to(@player, @game, style: @style).
        flat_map { |hand| hand.lines(width, usable: usable) }
    end

    def log(width, height)
      LogView.new(@game.game_log.lines, style: @style).lines(width, height)
    end

    def question
      [
        *Text.wrap(title.join(GAP), @window.width),
        *description,
        *Text.flow(choices, @window.width, gap: GAP)
      ]
    end

    # What is written on the card that the question is about, if there is one.

    def description
      card = @question.about

      card ? Text.wrap(card.description, @window.width, indent: 0) : []
    end

    def title
      asking = @style.player(@player, "#{@player}: #{@question.title}")
      extra  = @message ? @style.apply(:warning, "#{@message}.") : @question.help

      [@style.apply(:bold, asking), *extra]
    end

    def choices
      @question.choices.map { |key, text| "#{@style.apply(:bold, key)} #{text}" }
    end

    def heading(text)
      @style.apply :heading, text
    end

  end
end
