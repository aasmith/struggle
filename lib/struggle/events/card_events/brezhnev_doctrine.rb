module Events
  module CardEvents

    # USSR cards are worth one more for the rest of the turn.

    class BrezhnevDoctrine < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "BrezhnevDoctrine",
            player: USSR,
            effect: "USSR cards are worth 1 more op this turn, up to 4.",
          modifier: OpsModifier.new(amount: 1)
        )

        instructions << Instructions::Remove.new(
          card_ref: "BrezhnevDoctrine"
        )

        instructions
      end

    end

  end
end
