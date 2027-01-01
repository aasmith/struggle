module Events
  module CardEvents

    # USSR cards are worth one more for the rest of the turn, when all of the
    # points are spent in Southeast Asia.

    class VietnamRevolts < Instruction

      def action
        instructions = []

        instructions << Instructions::AddInfluence.new(
             influence: USSR,
                amount: 2,
          country_name: "Vietnam"
        )

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "VietnamRevolts",
            player: USSR,
            effect: "USSR cards are worth 1 more op this turn, if all of it is used in " \
                    "Southeast Asia.",
          modifier: OpsModifier.new(amount: 1, region: SoutheastAsia)
        )

        instructions << Instructions::Remove.new(
          card_ref: "VietnamRevolts"
        )

        instructions
      end

    end

  end
end
