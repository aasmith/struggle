module Events
  module CardEvents

    # Traps the USSR from its next action round. See Arbitrators::TrappedCardPlay.

    class BearTrap < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "BearTrap",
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
