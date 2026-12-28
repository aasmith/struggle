module Events
  module CardEvents

    class DuckAndCover < Instruction

      needs :defcon

      def action
        instructions = []

        instructions << Instructions::DegradeDefcon.new(
          cause: self
        )

        # The award depends on DEFCON after it has been degraded, which won't
        # have happened yet. If that takes it to 1, the game ends before
        # anything is awarded.

        instructions << Instructions::AwardVictoryPoints.new(
          player: US,
          amount: 5 - (defcon.value - 1)
        )

        instructions << Instructions::Discard.new(
          card_ref: "DuckAndCover"
        )

        instructions
      end

    end

  end
end
