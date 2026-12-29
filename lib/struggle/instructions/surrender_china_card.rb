module Instructions

  # Hands The China Card to the opponent, once it has been played.
  #
  # Formosan Resolution is cancelled when the US is the one to have played it.

  class SurrenderChinaCard < Instruction
    needs :china_card

    def action
      played_by = china_card.holder

      china_card.holder = played_by.opponent
      china_card.playable = false

      CancelEffect.new(card_ref: "FormosanResolution") if played_by.us?
    end
  end
end
