module Events
  module CardEvents

    class SocialistGovernments < Instruction

      needs :countries

      def action
        instructions = []

        instructions << Arbitrators::RemoveInfluence.new(
                     player: USSR,
                  influence: US,
              country_names: western_europe.map(&:name),
            total_influence: 3,
          limit_per_country: 2
        )

        instructions << Instructions::Discard.new(
          card_ref: "SocialistGovernments"
        )

        instructions
      end

      def western_europe
        countries.select { |c| c.in?(WesternEurope) }
      end

    end

  end
end
