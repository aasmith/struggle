module Events
  module CardEvents

    class MiddleEastScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: MiddleEast
        )

        instructions << Instructions::Discard.new(
          card_ref: "MiddleEastScoring"
        )

        instructions
      end

    end

  end
end
