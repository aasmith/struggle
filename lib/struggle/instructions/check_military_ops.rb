module Instructions

  # Awards points at the end of a turn if a player is short of military operations. The
  # log says how short they both are, even if that means that nobody gets any points.

  class CheckMilitaryOps < Instruction
    needs :military_ops, :defcon

    def action
      log "DEFCON %s requires %s military ops. %s, %s." % [
        defcon.value, defcon.value, *[US, USSR].map { |player| status(player) }
      ]

      result = military_ops.calculate_vp(defcon)

      Instructions::AwardVictoryPoints.new(
        player: result.player,
        amount: result.vp
      ) if result
    end

    # Such as "US has 2 (3 short)".

    def status(player)
      short = military_ops.shortfall(player, defcon)
      total = "%s has %s" % [player, military_ops.value(player)]

      short.zero? ? total : "%s (%s short)" % [total, short]
    end
  end
end
