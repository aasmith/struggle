module Events
  module CardEvents

    class DuckAndCover < Instruction

      needs :defcon

      def action
        instructions = []

        instructions << Instructions::DegradeDefcon.new

        # The award depends on DEFCON after it has been degraded, which won't
        # have happened yet. If that takes it to 1, the game ends before
        # anything is awarded.

        degraded = defcon.value - 1

        instructions << Instructions::Announce.new(
          message: "The award is 5 minus DEFCON, and DEFCON is %s." % degraded
        )

        instructions << Instructions::AwardVictoryPoints.new(
          player: US,
          amount: 5 - degraded
        )

        instructions << Instructions::Discard.new(
          card_ref: "DuckAndCover"
        )

        instructions
      end

    end

  end
end
