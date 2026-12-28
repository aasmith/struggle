module Instructions

  # Ends the effects of any event that only lasts for the turn.

  class ClearEventsThisTurn < Instruction

    needs :events_this_turn

    def action
      events_this_turn.clear
    end

  end
end
