module Instructions
  class AwardVictoryPoints < Instruction
    fancy_accessor :player, :amount

    needs :victory_track, :final_scoring

    def initialize(player:, amount:)
      super

      self.player = player
      self.amount = amount
    end

    # The first player to reach 20 VP wins the game immediately. The exception is
    # final scoring, where everything is added up before deciding who has won.

    def action
      log "%4s is awarded %s Victory Point%s." % [
        player, amount.zero? ? "no" : amount, amount == 1 ? "" : "s"
      ]

      victory_track.award(player, amount)

      instructions = []

      if victory_track.victory? && !final_scoring
        instructions << DeclareWinner.new(
          player: victory_track.victor,
          reason: "20 Victory Points"
        )

        instructions << EndGame.new
      end

      instructions
    end
  end
end
