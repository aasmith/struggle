module Events
  module CardEvents

    # The US loses all of its influence in West Germany, unless it discards a card
    # worth 3 or more operations.

    class Blockade < Instruction

      def action
        instructions = []

        instructions << Arbitrators::DiscardToPrevent.new(
                 player: US,
          minimum_value: 3,
               prevents: LoseWestGermany.new,
                passing: "Don't discard, and lose all US influence in West Germany"
        )

        instructions << Instructions::Remove.new(
          card_ref: "Blockade"
        )

        instructions
      end

      # Removes whatever is there once the US has decided. It could be less than when
      # Blockade was played, if the US has cancelled the Cuban Missile Crisis since.

      class LoseWestGermany < Instruction

        needs :countries

        def action
          west_germany = countries.find("West Germany")

          Instructions::RemoveInfluence.new(
               influence: US,
            country_name: "West Germany",
                  amount: west_germany.influence(US)
          )
        end

      end

    end

  end
end
