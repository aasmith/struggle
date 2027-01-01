module Events
  module CardEvents

    class AnEvilEmpire < Instruction

      def action
        instructions = []

        instructions << Instructions::AwardVictoryPoints.new(
          player: US,
          amount: 1
        )

        instructions << Instructions::CancelEffect.new(
          card_ref: "FlowerPower"
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "AnEvilEmpire",
            effect: "Flower Power can't be played for the event any more."
        )

        instructions << Instructions::Remove.new(
          card_ref: "AnEvilEmpire"
        )

        instructions
      end

    end

  end
end
