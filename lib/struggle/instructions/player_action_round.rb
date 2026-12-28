module Instructions
  class PlayerActionRound < Instruction

    fancy_accessor :player, :optional

    def initialize(player:, optional: false)
      super

      self.player = player
      self.optional = optional
    end

    def action
      instructions = []

      instructions << SetPhasingPlayer.new(player: player)
      instructions << SnapshotCountries.new

      instructions << Arbitrators::CardPlay.new(
        player: player,
        optional: optional
      )

      instructions << DisposeCurrentCards.new
      instructions << ClearCountriesSnapshot.new
      instructions << PlayerActionRoundEnd.new(player: player)

      instructions
    end
  end
end
