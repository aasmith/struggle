module Events
  module CardEvents

    # USSR cards are worth one more for the rest of the turn. See OpsModifiers.

    class BrezhnevDoctrine < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "BrezhnevDoctrine",
            player: USSR
        )

        instructions << Instructions::Remove.new(
          card_ref: "BrezhnevDoctrine"
        )

        instructions
      end

    end

  end
end
