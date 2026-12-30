##
# Deals cards from the deck, until every player has a hand of the +target+ size.
# If there are no more cards in the deck, the +discard+ pile is transferred into
# the deck.
#
module Instructions
  class DealCards < Instruction
    fancy_accessor :target, :players

    needs :deck, :hands, :discards, :events_this_turn

    def initialize(target:, players: [USSR, US])
      super

      self.target = target
      self.players = players
    end

    def action
      satisfied = players.to_h { |player| [player, false] }

      until satisfied.values.all? do
        players.each do |player|
          if hands.get(player).size < target
            if deck.empty?
              deck.add discards
              discards.clear
            end

            hands.add(player, deck.draw)
          else
            satisfied[player] = true
          end
        end
      end

      reveal_new_cards
    end

    # If an event keeps a hand revealed, then their opponent sees the new cards.

    def reveal_new_cards
      revealed = players.select do |player|
        events_this_turn.modifiers(player, RevealedHand).any?
      end

      revealed.map { |player| RevealHand.new(player: player) }
    end
  end
end
