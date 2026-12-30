module Events
  module CardEvents

    # The USSR reveals its hand, then the US gets a free move worth one operation.
    # See Ruling #10.

    class CiaCreated < Instruction

      def action
        instructions = []

        instructions << Instructions::RevealHand.new(player: USSR)

        instructions << Arbitrators::FreeMove.new(
          player: US,
             ops: 1
        )

        instructions << Instructions::Remove.new(
          card_ref: "CiaCreated"
        )

        instructions
      end

    end

  end
end
