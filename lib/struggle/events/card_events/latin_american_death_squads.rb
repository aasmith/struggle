module Events
  module CardEvents

    # Changes the die roll of coups in Central and South America for the rest of
    # the turn. The player adds one, and their opponent subtracts one.

    class LatinAmericanDeathSquads < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << modify_coups(player, +1, announce: true)
        instructions << modify_coups(player.opponent, -1, announce: false)

        instructions << Instructions::Discard.new(
          card_ref: "LatinAmericanDeathSquads"
        )

        instructions
      end

      def modify_coups(affected, amount, announce:)
        Instructions::PlaceInEffectThisTurn.new(
          card_ref: "LatinAmericanDeathSquads",
            player: affected,
            effect: "In Central and South America this turn, the %s adds 1 to its coup " \
                    "rolls, and the %s subtracts 1." % [player, player.opponent],
          modifier: CoupModifier.new(
             amount: amount,
            regions: [CentralAmerica, SouthAmerica]
          ),
          announce: announce
        )
      end

    end

  end
end
