module Events
  module CardEvents

    class Fidel < Instruction

      needs :countries

      def action
        instructions = []

        cuba = countries.find("Cuba")

        instructions << Instructions::RemoveInfluence.new(
          influence: US,
          country_name: "Cuba",
          amount: cuba.influence(US)
        )

        ussr_influence_for_control = cuba.stability - cuba.influence(USSR)

        if ussr_influence_for_control > 0

          log "USSR needs %s more points for control of Cuba." % [
            ussr_influence_for_control
          ]

          instructions << Instructions::AddInfluence.new(
            influence: USSR,
            country_name: "Cuba",
            amount: ussr_influence_for_control
          )
        end

        instructions << Instructions::Remove.new(
          card_ref: "Fidel"
        )

        instructions
      end

    end

  end
end
