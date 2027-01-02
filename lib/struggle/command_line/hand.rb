module CommandLine

  # Shows the cards that a player is holding, and The China Card if they have it. Only for
  # that player to see.
  #
  # They are numbered, in the order that they were dealt, so that a card keeps its number
  # while the player decides.

  class Hand

    TITLE = 11

    # The hands that a player can see. That's their own, and sometimes an event has revealed
    # their opponent's as well. Every card has a different number.

    def self.shown_to(player, game, style: Style.new(enabled: false))
      mine = new(game, player, style: style)

      return [mine] if game.events_this_turn.modifiers(player.opponent, RevealedHand).empty?

      [mine, new(game, player.opponent, style: style, first: mine.cards.size + 1)]
    end

    def initialize(game, player, style:, first: 1)
      @game   = game
      @player = player
      @style  = style
      @first  = first
    end

    def cards
      cards = @game.hand(@player).to_a
      cards += @game.cards.select(&:china_card?) if @game.china_card.holder == @player
      cards
    end

    # The number of each card, by its ref.

    def numbers
      cards.each.with_index(@first).to_h { |card, number| [card.ref, number.to_s] }
    end

    # Only the +usable+ ones stand out, if there's a question about them.

    def lines(width, usable: nil)
      items = cards.map do |card|
        label = "%s %s" % [numbers.fetch(card.ref), label(card)]

        usable.nil? || usable.include?(card.ref) ? label : faint(label)
      end

      items = ["Empty"] if items.empty?

      Text.with_title(title, Text.flow(items, width - TITLE, gap: "   "), TITLE)
    end

    # The same, but with what is written on each card. They each have their own line.

    def with_descriptions
      items = cards.map do |card|
        number = @style.apply(:bold, "#{numbers.fetch(card.ref)} #{name(card)}")

        "#{number} (#{details(card)}): #{card.description}"
      end

      [title, *(items.empty? ? ["Empty"] : items)]
    end

    # Everything else there is to know about a card, which doesn't have to be in this hand.

    def about(card)
      war  = { early: "Early War", mid: "Mid War", late: "Late War" }.fetch(card.phase)
      star = " Removed from the game after the event." if card.remove_after_event

      ["#{war}.#{star}", card.description]
    end

    def title
      @style.apply :heading, "#{@player} HAND".ljust(TITLE - 2)
    end

    def label(card)
      "#{name(card)} (#{details(card)})"
    end

    # The star is for cards that are removed after the event.

    def name(card)
      "#{card.name}#{"*" if card.remove_after_event}"
    end

    # Whose event it is, and what it's worth.

    def details(card)
      return "scoring" if card.scoring?

      side = card.side ? @style.player(card.side, card.side) + " " : ""

      "#{side}#{value(card)}"
    end

    # Shows both values if something has changed it.

    def value(card)
      return "face down" if card.china_card? && !@game.china_card.playable?

      value = @game.ops_modifiers.value(card, @player)

      value == card.ops! ? value : "#{card.ops!}→#{value}"
    end

    def faint(label)
      @style.apply :faint, label.gsub(Style::ESCAPE, "")
    end

  end
end
