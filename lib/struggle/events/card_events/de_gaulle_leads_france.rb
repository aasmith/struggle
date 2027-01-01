module Events
  module CardEvents

    class DeGaulleLeadsFrance < Instruction

      needs :countries

      def action
        instructions = []

        france = countries.find("France")

        instructions << Instructions::RemoveInfluence.new(
             influence: US,
          country_name: "France",
                amount: [2, france.influence(US)].min
        )

        instructions << Instructions::AddInfluence.new(
             influence: USSR,
          country_name: "France",
                amount: 1
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "DeGaulleLeadsFrance",
            effect: "NATO doesn't protect France."
        )

        instructions << Instructions::Remove.new(
          card_ref: "DeGaulleLeadsFrance"
        )

        instructions
      end

    end

  end
end
