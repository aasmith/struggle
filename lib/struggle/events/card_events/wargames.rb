module Events
  module CardEvents

    class Wargames < Instruction

      include NeutralEvent

      needs :defcon

      # The event is optional, but it is all or nothing.
      INPUTS = [
        Instructions::WargamesAwardVpAndEndGame,
        Instructions::Noop
      ]

      def action
        instructions = []

        if defcon.value == 2
          log "DEFCON is at 2, %s to decide Wargames outcome." %  [
            player
          ]

          instructions << Arbitrators::Basic.new(
             player: player,
             allows: INPUTS
          )

          instructions << Instructions::Remove.new(
            card_ref: "Wargames"
          )

        else
          log "Wargames requires DEFCON 2."
          log "DEFCON is at %s, so the event will not be executed." % [
            defcon.value
          ]

          instructions << Instructions::Discard.new(
            card_ref: "Wargames"
          )
        end

        instructions
      end

    end

  end
end
