module Instructions
  class EndGame < Instruction
    needs :victory, :engine

    # Stops play. Winner should be set by another instruction. if not set,
    # then winner will be nil and a draw is assumed.
    def action
      log "GAME OVER: Winner #{victory} (#{victory.reason})"

      engine.halt
    end
  end
end
