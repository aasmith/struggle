module Events
  module CardEvents

    class EuropeScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: Europe
        )

        instructions << Instructions::Discard.new(
          card_ref: "EuropeScoring"
        )

        instructions
      end

    end

  end
end
