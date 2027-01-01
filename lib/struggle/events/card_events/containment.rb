module Events
  module CardEvents

    # US cards are worth one more for the rest of the turn.

    class Containment < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "Containment",
            player: US,
            effect: "US cards are worth 1 more op this turn, up to 4.",
          modifier: OpsModifier.new(amount: 1)
        )

        instructions << Instructions::Remove.new(
          card_ref: "Containment"
        )

        instructions
      end

    end

  end
end
