module Events
  module CardEvents

    class OlympicGames < Instruction

      include NeutralEvent

      def action
        instructions = []

        # The opponent needs to decide whether to enter the olympics
        # or to boycott them.

        instructions << Arbitrators::Basic.new(
          player: player.opponent,
          allows: [Participate, Boycott]
        )

        instructions << Instructions::Discard.new(
          card_ref: "OlympicGames"
        )

        instructions
      end

      # The +player+ enters the games, which are sponsored by their opponent.

      class Participate < Instruction

        fancy_accessor :player

        needs :die

        def describe
          "Take part in the Olympic Games"
        end

        def action
          instructions = []

          sponsor_roll  = nil
          opponent_roll = nil

          sponsor = player.opponent

          loop do
            sponsor_roll  = die.roll
            opponent_roll = die.roll

            log "%4s rolls %s"              % [sponsor, sponsor_roll]
            log "%4s sponsor roll + 2 = %s" % [sponsor, sponsor_roll += 2]
            log "%4s rolls %s"              % [sponsor.opponent, opponent_roll]

            # Re-roll ties
            if sponsor_roll == opponent_roll
              log "Outcome is a tie, re-rolling"
            else
              break
            end
          end

          victor = sponsor_roll > opponent_roll ? sponsor : sponsor.opponent

          log "%4s is the high roller." % [victor]

          instructions << Instructions::AwardVictoryPoints.new(
            player: victor,
            amount: 2
          )

          instructions
        end

      end

      # The +player+ boycotts the games, so their opponent gets a free move for
      # sponsoring them.

      class Boycott < Instruction

        fancy_accessor :player

        def describe
          "Boycott the Olympic Games, which lowers DEFCON and gives the %s 4 ops" %
            player.opponent
        end

        def action
          instructions = []

          instructions << Instructions::DegradeDefcon.new

          instructions << Arbitrators::FreeMove.new(
            player: player.opponent,
               ops: 4
          )

          instructions
        end

      end

    end

  end
end
