module Events
  module CardEvents

    class AllianceForProgress < Instruction

      needs :countries

      def action
        instructions = []

        controlled = us_controlled_battlegrounds_in_americas

        controlled.each do |country|
          log "US gets 1 Victory Point for control of %s" % country.name
        end

        if controlled.any?
          instructions << Instructions::AwardVictoryPoints.new(
            player: US,
            amount: controlled.size
          )
        else
          log "The US doesn't control any battlegrounds in Central or South America."
        end

        instructions << Instructions::Remove.new(
          card_ref: "AllianceForProgress"
        )

        instructions
      end

      def us_controlled_battlegrounds_in_americas
        countries.
          select { |c| c.in?(CentralAmerica) || c.in?(SouthAmerica) }.
          select { |c| c.battleground? }.
          select { |c| c.controlled_by?(US) }
      end

    end

  end
end
