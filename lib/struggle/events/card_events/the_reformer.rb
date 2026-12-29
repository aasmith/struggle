module Events
  module CardEvents

    # The USSR adds influence in Europe, but can no longer attempt a coup there.
    # Also gives them a free move if Glasnost is played later.

    class TheReformer < Instruction

      needs :countries, :victory_track

      def action
        instructions = []

        instructions << Arbitrators::AddInfluence.new(
                     player: USSR,
                  influence: USSR,
              country_names: europe,
          limit_per_country: 2,
            total_influence: victory_track.leader == USSR ? 6 : 4
        )

        instructions << Instructions::PreventOperations.new(
                 player: USSR,
             operations: [COUP],
          country_names: europe
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "TheReformer"
        )

        instructions << Instructions::Remove.new(
          card_ref: "TheReformer"
        )

        instructions
      end

      def europe
        countries.
          select { |c| c.in?(Europe) }.
          map    { |c| c.name }
      end

    end

  end
end
