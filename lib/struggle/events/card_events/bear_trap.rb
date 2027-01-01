module Events
  module CardEvents

    # Traps the USSR from its next action round. See Arbitrators::TrappedCardPlay.

    class BearTrap < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "BearTrap",
            effect: "The USSR is trapped. In each action round it has to discard a " \
                    "card worth 2 or more ops, and roll 1 to 4 to escape.",
          modifier: Trap.new(player: USSR, card_ref: "BearTrap")
        )

        instructions << Instructions::Remove.new(
          card_ref: "BearTrap"
        )

        instructions
      end

    end

  end
end
