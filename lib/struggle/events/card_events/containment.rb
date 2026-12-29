module Events
  module CardEvents

    # US cards are worth one more for the rest of the turn. See OpsModifiers.

    class Containment < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "Containment",
            player: US
        )

        instructions << Instructions::Remove.new(
          card_ref: "Containment"
        )

        instructions
      end

    end

  end
end
