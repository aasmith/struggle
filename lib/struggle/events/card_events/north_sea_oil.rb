module Events
  module CardEvents

    # Prevents OPEC for the rest of the game, but only gives the US an eighth
    # action round this turn. See OptionalActionRound.

    class NorthSeaOil < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "NorthSeaOil"
        )

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "NorthSeaOil",
            player: US
        )

        instructions << Instructions::PreventPlayOfEvent.new(
          card_ref: "Opec",
            reason: "North Sea Oil is in effect."
        )

        instructions << Instructions::Remove.new(
          card_ref: "NorthSeaOil"
        )

        instructions
      end

    end

  end
end
