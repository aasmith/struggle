module Events
  module CardEvents

    # Traps the US from its next action round. See Arbitrators::TrappedCardPlay.

    class Quagmire < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "Quagmire",
          modifier: Trap.new(player: US, card_ref: "Quagmire")
        )

        instructions << Instructions::Remove.new(
          card_ref: "Quagmire"
        )

        instructions
      end

    end

  end
end
