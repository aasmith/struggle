module Events
  module CardEvents

    # Changes the die roll of coups in Central and South America for the rest of
    # the turn. The player adds one, and their opponent subtracts one.

    class LatinAmericanDeathSquads < Instruction

      needs :phasing_player

      def action
        instructions = []

        instructions << modify_coups(phasing_player, +1)
        instructions << modify_coups(phasing_player.opponent, -1)

        instructions << Instructions::Discard.new(
          card_ref: "LatinAmericanDeathSquads"
        )

        instructions
      end

      def modify_coups(player, amount)
        Instructions::PlaceInEffectThisTurn.new(
          card_ref: "LatinAmericanDeathSquads",
            player: player,
          modifier: CoupModifier.new(
             amount: amount,
            regions: [CentralAmerica, SouthAmerica]
          )
        )
      end

    end

  end
end
