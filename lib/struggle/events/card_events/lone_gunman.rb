module Events
  module CardEvents

    # The US reveals its hand, then the USSR gets a free move worth one operation.
    # See Ruling #10.

    class LoneGunman < Instruction

      def action
        instructions = []

        instructions << Instructions::RevealHand.new(player: US)

        instructions << Arbitrators::FreeMove.new(
          player: USSR,
             ops: 1
        )

        instructions << Instructions::Remove.new(
          card_ref: "LoneGunman"
        )

        instructions
      end

    end

  end
end
