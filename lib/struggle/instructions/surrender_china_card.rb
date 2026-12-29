module Instructions

  # Hands The China Card to the opponent, once it has been played.

  class SurrenderChinaCard < Instruction
    needs :china_card

    def action
      china_card.holder = china_card.holder.opponent
      china_card.playable = false
    end
  end
end
