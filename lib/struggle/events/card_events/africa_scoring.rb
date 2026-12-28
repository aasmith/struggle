module Events
  module CardEvents

    class AfricaScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: Africa
        )

        instructions << Instructions::Discard.new(
          card_ref: "AfricaScoring"
        )

        instructions
      end

    end

  end
end
