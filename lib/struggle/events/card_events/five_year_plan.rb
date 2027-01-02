module Events
  module CardEvents

    class FiveYearPlan < Instruction

      needs :hands, :rng

      def action
        instructions = []

        card = hands.get(USSR).sample(random: rng)

        if card
          reveal "Card '%s' has been randomly picked from the USSR hand." % [
            card.name
          ]

          show card

          instructions << Instructions::RemoveCardFromHand.new(
              player: USSR,
            card_ref: card.ref
          )

          if card.us?
            log "The card contains a US event."

            instructions << Instructions::PlayCard.new(
                   player: US,
                 card_ref: card.ref,
              card_action: EVENT
            )
          else
            log "The card does not contain a US event."
          end

          # Does nothing if the event has already disposed of the card.
          instructions << Instructions::Discard.new(
            card_ref: card.ref
          )
        else

          log "The USSR has no cards in their hand."
        end

        instructions << Instructions::Discard.new(
          card_ref: "FiveYearPlan"
        )

        instructions
      end

    end

  end
end
