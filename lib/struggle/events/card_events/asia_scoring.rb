module Events
  module CardEvents

    class AsiaScoring < Instruction

      def action
        instructions = []

        instructions << Instructions::ScoreRegion.new(
          region_name: Asia
        )

        instructions << Instructions::Discard.new(
          card_ref: "AsiaScoring"
        )

        instructions
      end

    end

  end
end
