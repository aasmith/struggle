module CommandLine

  # Decides which moves a player can take back by themselves. That's the latest ones, for
  # as long as nobody has learned anything since they were made:
  #
  #  * A die was rolled, or a card was shown or picked at random.
  #  * The other player has looked at their hand, so they're deciding what to do next.
  #  * The player has seen their new cards.
  #
  # Otherwise both of the players have to agree. There's no limit to how far back they can
  # go.
  #
  # Cards that were dealt don't matter until somebody has seen them. They would be dealt
  # the same ones again.

  class Takebacks

    # After continuing a game, there's no way to know what the players have already seen. So
    # they have to agree about every move from before that.

    def initialize(record)
      @record = record
      @unseen = false

      # Why both players have to agree, by how many moves there were at the time. They have
      # to go back to before that.
      @reasons = (1..record.moves.size).to_h do |count|
        [count, "it was before the game was continued"]
      end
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

    # Why both players have to agree to take back the latest move. Nil if they don't.

    def reason
      @reasons[count]
    end

    # If they both had to agree, then the dice are different afterwards. Otherwise they
    # would know what comes next.

    def take_back
      @record.undo seed: (rand(2**32) if reason)

      @unseen = false
      @reasons.select! { |earlier, _| earlier <= count }
    end

    private

    # The first reason is the one that matters, as the others only came later.

    def settle(reason)
      @reasons[count] ||= reason
    end

    def count
      @record.moves.size
    end

    def game
      @record.game
    end

  end
end
