module Events
  module CardEvents

    class JohnPaulIiElectedPope < Instruction

      needs :countries

      def action
        instructions = []

        poland = countries.find("Poland")

        instructions << Instructions::RemoveInfluence.new(
             influence: USSR,
          country_name: "Poland",
                amount: [2, poland.influence(USSR)].min
        )

        instructions << Instructions::AddInfluence.new(
             influence: US,
          country_name: "Poland",
                amount: 1
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "JohnPaulIiElectedPope"
        )

        instructions << Instructions::AllowPlayOfEvent.new(
          card_ref: "Solidarity"
        )

        instructions << Instructions::Remove.new(
          card_ref: "JohnPaulIiElectedPope"
        )

        instructions
      end

    end

  end
end
