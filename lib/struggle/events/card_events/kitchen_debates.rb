module Events
  module CardEvents

    class KitchenDebates < Instruction

      needs :countries

      def action
        instructions = []

        # Returns a remove or discard instruction based on whether
        # the award condition is true. See Rules 5.2 example 4.

        us, ussr = [US, USSR].map { |player| battlegrounds_controlled_by(player) }

        if us > ussr
          log "The US controls more battlegrounds than the USSR (%s to %s)." % [us, ussr]

          instructions << Instructions::AwardVictoryPoints.new(
            player: US,
            amount: 2
          )

          instructions << Instructions::Remove.new(
            card_ref: "KitchenDebates"
          )

        else
          log "The US doesn't control more battlegrounds than the USSR (%s to %s)." % [
            us, ussr
          ]

          instructions << Instructions::Discard.new(
            card_ref: "KitchenDebates"
          )

        end

        instructions
      end

      def battlegrounds_controlled_by(player)
        countries.count { |c| c.battleground? && c.controlled_by?(player) }
      end

    end

  end
end
