module Instructions

  # Hands The China Card to the opponent, once it has been played.

  class SurrenderChinaCard < Instruction
    needs :china_card

    def action
      ClaimChinaCard.new(player: china_card.holder.opponent, playable: false)
    end
  end
end
