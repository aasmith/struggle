module Instructions

  # The +player+ boycotts the games, so their opponent gets a free move for
  # sponsoring them. Arbitrators::Basic sets the player.

  class BoycottOlympicGames < Instruction

    fancy_accessor :player

    def action
      instructions = []

      instructions << Instructions::DegradeDefcon.new(
        cause: self
      )

      instructions << Arbitrators::FreeMove.new(
        player: player.opponent,
           ops: 4
      )

      instructions
    end

  end
end
