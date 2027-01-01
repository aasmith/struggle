module Events
  module CardEvents

    # The US gains control of Japan, and the USSR can no longer attempt a coup
    # or a realignment there.

    class UsJapanMutualDefensePact < Instruction

      needs :countries

      def action
        instructions = []

        japan = countries.find("Japan")

        us_influence_for_control =
          japan.stability + japan.influence(USSR) - japan.influence(US)

        if us_influence_for_control > 0
          instructions << Instructions::AddInfluence.new(
               influence: US,
                  amount: us_influence_for_control,
            country_name: "Japan"
          )
        end

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "UsJapanMutualDefensePact",
            effect: "The USSR can't attempt a coup or realignment in Japan.",
          modifier: Protection.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "UsJapanMutualDefensePact"
        )

        instructions
      end

      class Protection

        include CountryProtection

        def protects?(country, player, operation)
          player.ussr? && country.name == "Japan"
        end

      end

    end

  end
end
