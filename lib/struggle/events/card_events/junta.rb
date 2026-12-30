module Events
  module CardEvents

    # The player adds influence to a country in Central or South America. They can
    # then attempt a free coup or realignments in either region, but not
    # realignments in both. See Ruling #13.

    class Junta < Instruction

      include NeutralEvent

      needs :countries, :ops_modifiers, :cards

      def action
        instructions = []

        instructions << Arbitrators::AddInfluence.new(
                   player: player,
                influence: player,
            country_names: countries_in(CentralAmerica, SouthAmerica),
          total_influence: 2,
          total_countries: 1
        )

        free_coup = Arbitrators::FreeCoup.new(
                 player: player,
            ops_counter: ops_counter,
          country_names: countries_in(CentralAmerica, SouthAmerica)
        )

        # The first realignment decides which of these is used for the rest.

        realignments = [CentralAmerica, SouthAmerica].map do |region|
          Arbitrators::Realignment.new(
                   player: player,
              ops_counter: ops_counter,
            country_names: countries_in(region)
          )
        end

        instructions << Arbitrators::Proxy.new(
           player: player,
          choices: [free_coup, *realignments]
        )

        instructions << Instructions::Discard.new(
          card_ref: "Junta"
        )

        instructions
      end

      # A new counter each time, as each one keeps track of its own points.

      def ops_counter
        cards.find_by_ref("Junta").ops_counter(ops_modifiers.for(player))
      end

      def countries_in(*regions)
        countries.
          select { |c| regions.any? { |region| c.in?(region) } }.
          map    { |c| c.name }
      end

    end

  end
end
