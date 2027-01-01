module CommandLine

  # Shows the whole game. The map is in four columns, from west to east like the board.
  # Every country is always in the same place, so that players can learn where to look.
  #
  # It only has what both players know, so it can be shown to either of them.

  class Screen

    GAP   = "  "
    WIDTH = Board::WIDTH * 4 + GAP.size * 3

    def initialize(game, style:)
      @style   = style
      @status  = Status.new(game, style: style)
      @scoring = Scoring.new(game, style: style)
      @in_play = InPlay.new(game, width: WIDTH, style: style)

      @board = Board.new(
        game.countries, style: style,
        restricted: game.defcon.one? ? [] : game.defcon.restricted_regions
      )
    end

    def to_s
      stack(side_by_side(columns), @in_play.lines).join("\n")
    end

    def columns
      [
        stack(*groups("CENTRAL AMERICA", "SOUTH AMERICA"), @scoring.lines),
        stack(*groups("WESTERN EUROPE", "EAST AND WEST", "EASTERN EUROPE"), key),
        stack(*groups("MIDDLE EAST", "AFRICA")),
        stack(@status.lines, *groups("ASIA", "SOUTHEAST ASIA"))
      ]
    end

    def groups(*titles)
      titles.map { |title| @board.group(title) }
    end

    # Puts lists of lines below each other, with an empty line between them.

    def stack(*lists)
      lists.reject(&:empty?).flat_map { |lines| ["", *lines] }.drop(1)
    end

    def key
      [
        "#{Board::BATTLEGROUND} battleground   #{Board::CONTROL} control",
        "Presence, Domination, Control"
      ].map { |line| @style.apply(:faint, line) }
    end

    def side_by_side(columns)
      Array.new(columns.map(&:size).max) do |i|
        columns.map { |lines| Style.pad(lines[i].to_s, Board::WIDTH) }.
          join(GAP).rstrip
      end
    end

  end
end
