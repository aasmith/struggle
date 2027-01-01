module Events
  module CardEvents

    # Improves DEFCON, and both players subtract one from the die roll of coups
    # for the rest of the turn. The player can also take back a discarded card.

    class SaltNegotiations < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Instructions::ImproveDefcon.new(amount: 2)

        [US, USSR].each do |player|
          instructions << Instructions::PlaceInEffectThisTurn.new(
            card_ref: "SaltNegotiations",
              player: player,
              effect: "Both players subtract 1 from their coup rolls this turn.",
            modifier: CoupModifier.new(amount: -1),
            announce: player.us?
          )
        end

        instructions << Arbitrators::ReclaimChoice.new(
          player: player
        )

        instructions << Instructions::Remove.new(
          card_ref: "SaltNegotiations"
        )

        instructions
      end

    end

  end
end
