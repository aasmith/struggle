module Events
  module CardEvents

    class SouthAmericaScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: SouthAmerica
        )

        instructions << Instructions::Discard.new(
          card_ref: "SouthAmericaScoring"
        )

        instructions
      end

    end

  end
end
