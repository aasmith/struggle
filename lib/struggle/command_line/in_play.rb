module CommandLine

  # Lists the cards that are in play right now, which both players know about: the events in
  # effect, and whatever is being played. Goes below the board, as there can be a lot of
  # them in a long game.

  class InPlay

    TITLE = 11

    def initialize(game, width:, style:)
      @game  = game
      @width = width
      @style = style
    end

    def lines
      [
        ["PLAYING",   playing],
        ["HEADLINES", headlines],
        ["IN EFFECT", @game.events_in_effect.map { |ref| name(ref) }],
        ["THIS TURN", this_turn]
      ].flat_map { |title, items| items.empty? ? [] : list(title, items) }
    end

    def playing
      @game.current_cards.map(&:name)
    end

    # Only says that a player has chosen, until both of the headlines are revealed. There
    # aren't any outside of the headline phase.

    def headlines
      [US, USSR].filter_map do |player|
        status = @game.headlines.status(player)

        "#{player}: #{status}" unless status == "none"
      end
    end

    def this_turn
      [US, USSR].flat_map do |player|
        @game.events_this_turn.details(player).map do |ref, modifier|
          "#{player}: #{name(ref)}#{region(modifier)}"
        end
      end
    end

    # Some events depend on a region that a player chose.

    def region(modifier)
      " in #{modifier.region_name}" if InfluenceRestriction === modifier
    end

    # The title, with the items next to it, on as many lines as it takes.

    def list(title, items)
      lines = [+""]

      items.each_with_index do |item, i|
        item = "#{item}," unless i == items.size - 1

        lines << +"" if lines.last.size + item.size + 1 > @width - TITLE

        lines.last << " " unless lines.last.empty?
        lines.last << item
      end

      lines.each_with_index.map do |line, i|
        i.zero? ? "#{@style.apply(:heading, title.ljust(TITLE - 2))}  #{line}" :
          " " * TITLE + line
      end
    end

    def name(card_ref)
      @game.cards.find_by_ref(card_ref).name
    end

  end
end
