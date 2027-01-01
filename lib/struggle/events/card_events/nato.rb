module Events
  module CardEvents

    # The USSR can no longer attempt coups or realignments in countries in Europe
    # that the US controls. Brush War also checks if this is in effect.

    class Nato < Instruction

      needs :events_in_effect

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "Nato",
            effect: "The USSR can't attempt a coup or realignment in any country in " \
                    "Europe that the US controls.",
          modifier: Protection.new(events_in_effect)
        )

        instructions << Instructions::Remove.new(
          card_ref: "Nato"
        )

        instructions
      end

      class Protection

        include CountryProtection

        # A country isn't protected if this event is in effect.

        EXCEPTIONS = {
          "France"       => "DeGaulleLeadsFrance",
          "West Germany" => "WillyBrandt"
        }

        def initialize(events_in_effect)
          @events_in_effect = events_in_effect
        end

        def protects?(country, player, operation)
          player.ussr? &&
            country.in?(Europe) &&
            country.controlled_by?(US) &&
            !exception?(country)
        end

        def exception?(country)
          @events_in_effect.include?(EXCEPTIONS[country.name])
        end

      end

    end

  end
end
