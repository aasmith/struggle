module Events
  module CardEvents

    # The US subtracts one from realignment rolls for the rest of the turn.

    class IranContraScandal < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "IranContraScandal",
            player: US,
            effect: "The US subtracts 1 from its realignment rolls this turn.",
          modifier: RealignmentModifier.new(amount: -1)
        )

        instructions << Instructions::Remove.new(
          card_ref: "IranContraScandal"
        )

        instructions
      end

    end

  end
end
