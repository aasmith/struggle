module CommandLine

  # What has happened since a player last decided something, for them to read before they
  # see their hand.
  #
  # The log only has the names of cards. The player might not know the ones that their
  # opponent used, so what is written on them goes below the line where they came up.

  class News

    # Use +from+ for how many lines of the log the player has already read.

    def initialize(log, from:, window:, style:)
      @log   = log
      @from  = from
      @style = style

      # Anything earlier than this can't fit in the window, so it wouldn't be seen.
      @visible = [from, log.lines.size - window.height].max
    end

    def lines
      cards = cards_by_line

      @log.lines.each.with_index(1).drop(@from).flat_map do |line, number|
        [line, *cards.fetch(number, []).map { |card| describe(card) }]
      end
    end

    private

    # Each card only once, even if it's used for the event and then for operations.

    def cards_by_line
      visible = @log.shown.select { |number, _| number > @visible }

      visible.uniq(&:last).group_by(&:first).transform_values { |shown| shown.map(&:last) }
    end

    def describe(card)
      "#{@style.apply(:bold, card.name)} (#{kind(card)}): #{card.description}"
    end

    # Whose event it is, and how many operations are printed on the card.

    def kind(card)
      return "scoring card" if card.scoring?

      ops = card.ops! == 1 ? "1 op" : "#{card.ops!} ops"

      card.china_card? ? ops : "#{event(card)}, #{ops}"
    end

    def event(card)
      card.neutral? ? "neutral event" : @style.player(card.side, "#{card.side} event")
    end

  end
end
