module Events
  module CardEvents

    class DeStalinization < Instruction

      def action
        instructions = []

        instructions << Arbitrators::RelocateInfluence.new(
                     player: USSR,
            total_influence: 4,
          limit_per_country: 2
        )

        instructions << Instructions::Remove.new(
          card_ref: "DeStalinization"
        )

        instructions
      end

    end

  end
end
