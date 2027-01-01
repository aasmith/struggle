module Events
  module CardEvents

    class IranianHostageCrisis < Instruction

      needs :countries

      def action
        instructions = []

        iran = countries.find("Iran")

        instructions << Instructions::RemoveInfluence.new(
             influence: US,
          country_name: "Iran",
                amount: iran.influence(US)
        )

        instructions << Instructions::AddInfluence.new(
             influence: USSR,
          country_name: "Iran",
                amount: 2
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "IranianHostageCrisis",
            effect: "Terrorism makes the US discard 2 cards instead of 1."
        )

        instructions << Instructions::Remove.new(
          card_ref: "IranianHostageCrisis"
        )

        instructions
      end

    end

  end
end
