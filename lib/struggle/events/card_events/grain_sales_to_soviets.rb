module Events
  module CardEvents

    # The US draws a card from the USSR hand at random, and either plays it or
    # returns it. If it's returned, or there are no cards, then the US uses the
    # operations of this card instead. See RULINGS.md for the finer points.

    class GrainSalesToSoviets < Instruction

      needs :hands, :rng

      def action
        instructions = []

        card = hands.get(USSR).sample(random: rng)

        if card
          log "Card '%s' has been randomly picked from the USSR hand." % [
            card.name
          ]

          instructions << DrawnCardPlay.new(
              player: US,
            card_ref: card.ref,
            if_returned: conduct_operations
          )
        else
          log "The USSR has no cards in their hand."

          instructions << conduct_operations
        end

        instructions << Instructions::Discard.new(
          card_ref: "GrainSalesToSoviets"
        )

        instructions
      end

      def conduct_operations
        Arbitrators::FreeMove.new(player: US, ops: 2)
      end

      # Waits for the player to play a card from their opponent's hand, following
      # the same rules as if it was their own. They can return it by playing a Noop
      # instruction.

      class DrawnCardPlay < Arbitrators::CardPlay

        fancy_accessor :player, :card_ref, :if_returned

        needs :headline_phase

        def initialize(player:, card_ref:, if_returned:)
          super(player: player)

          self.card_ref = card_ref
          self.if_returned = if_returned
        end

        # The card stays in the opponent's hand until it is played.

        def accept(move)
          return [*super, if_returned] if noop?(move)

          take_card = Instructions::RemoveCardFromHand.new(
              player: player.opponent,
            card_ref: card_ref
          )

          [take_card, *super]
        end

        def accepts?(move)
          super && !prevented_in_headline?(move)
        end

        # Can the player return the card? Not once they have begun to play it.

        def must_play?
          second_part?
        end

        def card_in_possession?(move)
          move.instruction.card_ref == card_ref
        end

        def prevented_in_headline?(move)
          return false unless headline_phase && card_play?(move)

          move.instruction.card_action == EVENT &&
            cards.find_by_ref(card_ref).prevent_in_headline?
        end

        # This isn't a new action round, so nothing is waiting for it.

        def reactions_to(move)
          []
        end

      end

    end

  end
end
