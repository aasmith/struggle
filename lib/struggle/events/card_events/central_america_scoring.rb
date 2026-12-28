module Events
  module CardEvents

    class CentralAmericaScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: CentralAmerica
        )

        instructions << Instructions::Discard.new(
          card_ref: "CentralAmericaScoring"
        )

        instructions
      end

    end

  end
end
