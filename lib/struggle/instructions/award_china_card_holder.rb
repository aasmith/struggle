module Instructions

  class AwardChinaCardHolder < Instruction

    needs :china_card

    def action
      instructions = []

      log "%4s is holding The China Card at the end of the game." % china_card.holder

      instructions << AwardVictoryPoints.new(
        player: china_card.holder,
        amount: 1
      )

      instructions
    end

  end

end
