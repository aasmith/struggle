module CommandLine

  # Decides which moves a player can take back by themselves. That's the latest ones, for
  # as long as nobody has learned anything since they were made:
  #
  #  * A die was rolled, or a card was shown or picked at random.
  #  * The other player has looked at their hand, so they're deciding what to do next.
  #  * The player has seen their new cards.
  #
  # Cards that were dealt don't matter until somebody has seen them. They would be dealt
  # the same ones again.

  class Takebacks

    # After continuing a game, there's no way to know what the players have already seen.

    def initialize(record)
      @record  = record
      @unseen  = false

      settle "it was before the game was continued"
    end

    # Makes a move, and notices if it gives anything away.

    def make(move)
      # Finishes anything that isn't because of this move, such as dealing the first cards.
      game.hint

      before = [game.die.rolls, game.game_log.reveals, game.deck.drawn]

      @record.accept move

      rolled, revealed, drawn = before.
        zip([game.die.rolls, game.game_log.reveals, game.deck.drawn]).
        map { |was, is| is > was }

      @unseen ||= drawn

      settle "a secret card was shown" if revealed
      settle "a die was rolled"        if rolled
    end

    # The player is about to see their hand.

    def shown_to(player)
      latest = @record.moves.last

      return unless latest

      if latest["player"] != player.to_s
        settle "the #{player} has already seen it"
      elsif @unseen
        settle "the #{player} has already seen their new cards"
      end

      @unseen = false
    end

    # Why the latest move can't be taken back. Nil if it can.

    def problem
      return "There is nothing to take back" if @record.moves.empty?

      "You can't take that back, as #{@reason}" if @record.moves.size <= @settled
    end

    def take_back
      @unseen = false

      @record.undo
    end

    private

    # Everything up to now has to stay as it is.

    def settle(reason)
      @settled = @record.moves.size
      @reason  = reason
    end

    def game
      @record.game
    end

  end
end
