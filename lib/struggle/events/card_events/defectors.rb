module Events
  module CardEvents

    # Always the first headline to be played, so the USSR headline is still
    # waiting to be cancelled.
    #
    # If the USSR headlines this, then there is nothing left to cancel, and the US
    # doesn't gain anything, as it isn't an action round.
    #
    # The event is no different when this is drawn by Five Year Plan. See Ruling
    # #8.

    class Defectors < Instruction

      needs :headline_phase, :phasing_player

      def action
        instructions = []

        if headline_phase
          instructions << Instructions::CancelHeadline.new(player: USSR)

        elsif phasing_player.ussr?
          instructions << Instructions::AwardVictoryPoints.new(
            player: US,
            amount: 1
          )

        else
          log "Defectors only gives the US a point in a USSR action round."
        end

        instructions << Instructions::Discard.new(
          card_ref: "Defectors"
        )

        instructions
      end

    end

  end
end
