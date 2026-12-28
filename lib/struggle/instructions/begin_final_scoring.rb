module Instructions

  class BeginFinalScoring < Instruction

    needs :final_scoring

    def action
      log "Final Scoring has begun."

      final_scoring.active = true
    end

    def needs_raw?
      true
    end

  end
end
