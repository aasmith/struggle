module Events
  module CardEvents

    # The USSR either removes the US from Eastern Europe, or adds to its own
    # influence there. Allows NATO to be played.

    class WarsawPactFormed < Instruction

      needs :countries

      def action
        instructions = []

        erase_us_influence = Arbitrators::EraseInfluence.new(
                   player: USSR,
                influence: US,
            country_names: eastern_europe,
          total_countries: 4
        )

        add_ussr_influence = Arbitrators::AddInfluence.new(
                     player: USSR,
                  influence: USSR,
              country_names: eastern_europe,
          limit_per_country: 2,
            total_influence: 5
        )

        instructions << Arbitrators::Proxy.new(
               player: USSR,
              choices: [erase_us_influence, add_ussr_influence],
          allows_noop: false
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "WarsawPactFormed"
        )

        instructions << Instructions::AllowPlayOfEvent.new(
          card_ref: "Nato"
        )

        instructions << Instructions::Remove.new(
          card_ref: "WarsawPactFormed"
        )

        instructions
      end

      def eastern_europe
        countries.
          select { |c| c.in?(EasternEurope) }.
          map    { |c| c.name }
      end

    end

  end
end
