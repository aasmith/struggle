module Events
  module CardEvents

    # The US loses all of its influence in West Germany, unless it discards a card
    # worth 3 or more operations.

    class Blockade < Instruction

      needs :countries

      def action
        instructions = []

        west_germany = countries.find("West Germany")

        remove_influence = Instructions::RemoveInfluence.new(
             influence: US,
          country_name: "West Germany",
                amount: west_germany.influence(US)
        )

        instructions << Arbitrators::DiscardToPrevent.new(
                 player: US,
          minimum_value: 3,
               prevents: remove_influence
        )

        instructions << Instructions::Remove.new(
          card_ref: "Blockade"
        )

        instructions
      end

    end

  end
end
