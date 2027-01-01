module Events
  module CardEvents

    # The opponent's cards are worth one less for the rest of the turn.

    class RedScarePurge < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "RedScarePurge",
            player: player.opponent,
            effect: "%s cards are worth 1 less op this turn, but at least 1." %
                    player.opponent,
          modifier: OpsModifier.new(amount: -1)
        )

        instructions << Instructions::Discard.new(
          card_ref: "RedScarePurge"
        )

        instructions
      end

    end

  end
end
