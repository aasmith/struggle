module Events
  module CardEvents

    # Traps the US from its next action round. See Arbitrators::TrappedCardPlay.

    class Quagmire < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "Quagmire",
            effect: "The US is trapped. In each action round it has to discard a " \
                    "card worth 2 or more ops, and roll 1 to 4 to escape.",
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
