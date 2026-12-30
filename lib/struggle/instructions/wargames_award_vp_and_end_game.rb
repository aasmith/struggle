module Instructions

  # The +player+ gives their opponent 6 VP. Arbitrators::Basic sets the player.

  class WargamesAwardVpAndEndGame < Instruction

    fancy_accessor :player

    def action
      instructions = []

      log "%4s chooses to award %s 6 VP and end the game!" % [
        player,
        player.opponent
      ]

      instructions << Instructions::AwardVictoryPoints.new(
        player: player.opponent,
        amount: 6
      )

      # This may not happen if the VP award leads to a VP-based victory.

      instructions << DeclareLeaderAsWinner.new(reason: "Wargames")

      instructions << EndGame.new

      instructions
    end

  end
end
