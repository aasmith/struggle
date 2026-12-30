module Events
  module CardEvents

    class HowILearnedToStopWorrying < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Arbitrators::Basic.new(
          player: player,
          allows: [
            Instructions::SetDefcon,
            Instructions::Noop
          ]
        )

        instructions << Instructions::IncrementMilitaryOps.new(
          player: player,
          amount: 5
        )

        instructions << Instructions::Remove.new(
          card_ref: "HowILearnedToStopWorrying"
        )

        instructions
      end

    end

  end
end
