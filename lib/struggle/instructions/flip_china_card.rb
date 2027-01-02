module Instructions
  class FlipChinaCard < Instruction
    needs :china_card

    def action
      log "The China Card is face up again." unless china_card.playable?

      china_card.flip_up
    end
  end
end
