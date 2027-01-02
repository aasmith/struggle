module Events
  module CardEvents

    class ArmsRace < Instruction

      include NeutralEvent

      needs :military_ops, :defcon

      def action
        instructions = []

        if vp_award.zero?
          log "The %s doesn't have more military ops than the %s." % [
            player, player.opponent
          ]
        else
          instructions << Instructions::AwardVictoryPoints.new(
            player: player,
            amount: vp_award
          )
        end

        instructions << Instructions::Discard.new(
          card_ref: "ArmsRace"
        )

        instructions
      end

      def vp_award
        opponent = player.opponent

        more = military_ops.value(player) >  military_ops.value(opponent)
        met  = military_ops.value(player) >= defcon.value

        if    more && met then 3
        elsif more        then 1
        else  0
        end
      end

    end

  end
end
