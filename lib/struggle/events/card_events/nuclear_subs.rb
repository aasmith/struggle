module Events
  module CardEvents

    # US coups in battlegrounds don't affect DEFCON for the rest of the turn.

    class NuclearSubs < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "NuclearSubs",
            player: US,
            effect: "US coups in battlegrounds don't affect DEFCON this turn.",
          modifier: CoupModifier.new(affects_defcon: false)
        )

        instructions << Instructions::Remove.new(
          card_ref: "NuclearSubs"
        )

        instructions
      end

    end

  end
end
