module Instructions

  # Ends the game if DEFCON has reached 1. The phasing player is responsible,
  # and loses the game.

  class CheckDefcon < Instruction

    needs :defcon, :phasing_player

    def action
      instructions = []

      if defcon.one?
        instructions << DeclareWinner.new(
          player: phasing_player.opponent,
          reason: "DEFCON set to 1 by #{phasing_player}"
        )

        instructions << EndGame.new
      end

      instructions
    end
  end
end
