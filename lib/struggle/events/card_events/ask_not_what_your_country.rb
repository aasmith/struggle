module Events
  module CardEvents

    # The US discards as many cards as it likes, and then draws the same number.
    # Nothing is drawn until it has finished discarding.

    class AskNotWhatYourCountry < Instruction

      needs :hands

      def action
        instructions = []

        hand_size = hands.get(US).size

        instructions << Arbitrators::DiscardChoice.new(
          player: US,
           limit: hand_size
        )

        instructions << Instructions::DealCards.new(
          players: [US],
           target: hand_size
        )

        instructions << Instructions::Remove.new(
          card_ref: "AskNotWhatYourCountry"
        )

        instructions
      end

    end

  end
end
