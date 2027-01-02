module Events
  module CardEvents

    class ArmsRace < Instruction

      include NeutralEvent

      needs :military_ops, :defcon

      def action
        instructions = []

        if more?
          log "The %s has more military ops than the %s (%s), %s the %s that DEFCON " \
            "requires." % [
              player, player.opponent, totals, met? ? "and" : "but not", defcon.value
            ]

          instructions << Instructions::AwardVictoryPoints.new(
            player: player,
            amount: met? ? 3 : 1
          )
        else
          log "The %s doesn't have more military ops than the %s (%s)." % [
            player, player.opponent, totals
          ]
        end

        instructions << Instructions::Discard.new(
          card_ref: "ArmsRace"
        )

        instructions
      end

      def more?
        military_ops.value(player) > military_ops.value(player.opponent)
      end

      def met?
        military_ops.value(player) >= defcon.value
      end

      def totals
        "%s to %s" % [player, player.opponent].map { |p| military_ops.value(p) }
      end

    end

  end
end
