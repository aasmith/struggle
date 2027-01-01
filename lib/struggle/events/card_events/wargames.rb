module Events
  module CardEvents

    class Wargames < Instruction

      include NeutralEvent

      needs :defcon

      def action
        instructions = []

        if defcon.value == 2
          log "DEFCON is at 2, %s to decide Wargames outcome." %  [
            player
          ]

          # The event is optional, but it is all or nothing.

          instructions << Arbitrators::Basic.new(
            player: player,
            allows: [AwardVpAndEndGame, Instructions::Noop],
            passing: "Don't end the game"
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

      # The +player+ gives their opponent 6 VP.

      class AwardVpAndEndGame < Instruction

        fancy_accessor :player

        def describe
          "Give the %s 6 VP, and end the game" % player.opponent
        end

        def action
          instructions = []

          log "%4s chooses to award %s 6 VP and end the game!" % [
            player,
            player.opponent
          ]

          instructions << Instructions::AwardVictoryPoints.new(
            player: player.opponent,
            amount: 6
          )

          # This may not happen if the VP award leads to a VP-based victory.

          instructions << Instructions::DeclareLeaderAsWinner.new(
            reason: "Wargames"
          )

          instructions << Instructions::EndGame.new

          instructions
        end

      end

    end

  end
end
