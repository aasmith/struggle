module Events
  module CardEvents

    class OneSmallStep < Instruction

      include NeutralEvent

      needs :space_race

      def action
        instructions = []

        if behind_on_space_race?
          instructions << Instructions::AdvanceSpaceRace.new(
            player: player,
            amount: 2
          )
        else
          log "The %s isn't behind in the space race." % player
        end

        instructions << Instructions::Discard.new(
          card_ref: "OneSmallStep"
        )

        instructions
      end

      def behind_on_space_race?
        space_race.position(player) < space_race.position(player.opponent)
      end

    end

  end
end
