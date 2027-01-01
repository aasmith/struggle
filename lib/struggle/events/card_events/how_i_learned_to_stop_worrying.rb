module Events
  module CardEvents

    class HowILearnedToStopWorrying < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << DefconChoice.new(player: player)

        instructions << Instructions::IncrementMilitaryOps.new(
          player: player,
          amount: 5
        )

        instructions << Instructions::Remove.new(
          card_ref: "HowILearnedToStopWorrying"
        )

        instructions
      end

      # Waits for the player to set DEFCON to any level. They can leave it as it is by
      # playing a Noop instruction.

      class DefconChoice < Arbitrators::Basic

        needs :defcon

        def initialize(player:)
          super(
            player: player,
            allows: [Instructions::SetDefcon, Instructions::Noop],
            passing: "Leave DEFCON as it is"
          )
        end

        def accepts?(move)
          super && (noop?(move) || defcon.valid?(move.instruction.amount))
        end

        def question
          "Set DEFCON"
        end

        def possible_instructions
          levels = (1..5).map { |amount| Instructions::SetDefcon.new(amount: amount) }

          [*levels, Instructions::Noop.new]
        end

      end

    end

  end
end
