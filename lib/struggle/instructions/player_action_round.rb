module Instructions
  class PlayerActionRound < Instruction

    fancy_accessor :player, :optional

    needs :events_in_effect

    def initialize(player:, optional: false)
      super

      self.player = player
      self.optional = optional
    end

    def action
      instructions = []

      instructions << SetPhasingPlayer.new(player: player)
      instructions << SnapshotCountries.new

      instructions << card_play

      instructions << DisposeCurrentCards.new
      instructions << ClearCountriesSnapshot.new
      instructions << PlayerActionRoundEnd.new(player: player)

      instructions
    end

    # A trap only makes a difference if the player was in it before the round
    # began.

    def card_play
      trap = Trap.for(player, events_in_effect)

      if trap
        Arbitrators::TrappedCardPlay.new(
            player: player,
          optional: optional,
              trap: trap
        )
      else
        Arbitrators::CardPlay.new(
            player: player,
          optional: optional
        )
      end
    end
  end
end
