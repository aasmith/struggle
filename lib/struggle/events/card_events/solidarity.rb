module Events
  module CardEvents

    class Solidarity < Instruction

      def action
        instructions = []

        instructions << Instructions::AddInfluence.new(
             influence: US,
                amount: 3,
          country_name: "Poland"
        )

        instructions << Instructions::Remove.new(
          card_ref: "Solidarity"
        )

        instructions
      end

    end

  end
end
