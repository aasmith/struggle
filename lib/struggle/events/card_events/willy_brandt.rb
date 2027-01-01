module Events
  module CardEvents

    class WillyBrandt < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "WillyBrandt",
            effect: "NATO doesn't protect West Germany."
        )

        instructions << Instructions::AwardVictoryPoints.new(
          player: USSR,
          amount: 1
        )

        instructions << Instructions::AddInfluence.new(
             influence: USSR,
                amount: 1,
          country_name: "West Germany"
        )

        instructions << Instructions::Remove.new(
          card_ref: "WillyBrandt"
        )

        instructions
      end

    end

  end
end
