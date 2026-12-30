module Events
  module CardEvents

    # Prevents OPEC for the rest of the game, but only gives the US an eighth
    # action round this turn.

    class NorthSeaOil < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "NorthSeaOil"
        )

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "NorthSeaOil",
            player: US,
          modifier: ExtraActionRound.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "NorthSeaOil"
        )

        instructions
      end

    end

  end
end
