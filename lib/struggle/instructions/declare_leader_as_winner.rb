module Instructions

  # Declares whoever is ahead on the victory track as the winner. If nobody is
  # ahead then there is no winner, and the game is a draw.

  class DeclareLeaderAsWinner < Instruction
    fancy_accessor :reason

    needs :victory_track

    def initialize(reason:)
      super

      self.reason = reason
    end

    def action
      DeclareWinner.new(player: victory_track.leader, reason: reason)
    end
  end
end
