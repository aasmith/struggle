module Events
  module CardEvents

    class NuclearTestBan < Instruction

      include NeutralEvent

      needs :defcon

      def action
        instructions = []

        log "The award is DEFCON minus 2, and DEFCON is %s." % defcon.value

        instructions << Instructions::AwardVictoryPoints.new(
          player: player,
          amount: defcon.value - 2
        )

        instructions << Instructions::ImproveDefcon.new(
          amount: 2
        )

        instructions << Instructions::Discard.new(
          card_ref: "NuclearTestBan"
        )

        instructions
      end

    end

  end
end
