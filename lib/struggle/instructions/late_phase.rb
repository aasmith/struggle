module Instructions

  class LatePhase < Instruction

    def action
      instructions = []

      log "The Late War begins, and its cards are added to the deck."

      instructions << AddToDeck.new(phase: :late)

      3.times do
        instructions << Turn.new(num_cards: 9, num_rounds: 7)
      end

      instructions
    end

  end

end
