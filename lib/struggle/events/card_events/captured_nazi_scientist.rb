module Events
  module CardEvents

    class CapturedNaziScientist < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Instructions::AdvanceSpaceRace.new(
          player: player,
          amount: 1
        )

        instructions << Instructions::Remove.new(
          card_ref: "CapturedNaziScientist"
        )

        instructions
      end

    end

  end
end
