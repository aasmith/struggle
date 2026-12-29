module Events
  module CardEvents

    class MuslimRevolution < Instruction

      COUNTRY_NAMES = ["Sudan", "Iran", "Iraq", "Egypt", "Libya",
                       "Saudi Arabia", "Syria", "Jordan"]

      def action
        instructions = []

        instructions << Arbitrators::EraseInfluence.new(
                   player: USSR,
                influence: US,
            country_names: COUNTRY_NAMES,
          total_countries: 2
        )

        instructions << Instructions::Discard.new(
          card_ref: "MuslimRevolution"
        )

        instructions
      end

    end

  end
end
