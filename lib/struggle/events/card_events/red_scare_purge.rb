module Events
  module CardEvents

    # The opponent's cards are worth one less for the rest of the turn.

    class RedScarePurge < Instruction

      needs :phasing_player

      def action
        instructions = []

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "RedScarePurge",
            player: phasing_player.opponent,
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
