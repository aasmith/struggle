module Events
  module CardEvents

    class TrumanDoctrine < Instruction

      needs :countries

      def action
        instructions = []

        instructions << Arbitrators::EraseInfluence.new(
                   player: US,
                influence: USSR,
            country_names: uncontrolled_in_europe,
          total_countries: 1
        )

        instructions << Instructions::Remove.new(
          card_ref: "TrumanDoctrine"
        )

        instructions
      end

      # Uncontrolled means by either player. See Ruling #1.

      def uncontrolled_in_europe
        countries.
          select { |c| c.in?(Europe) && c.uncontrolled? }.
          map    { |c| c.name }
      end

    end

  end
end
