module Instructions

  # An eighth action round for the player, if they qualify. They can pass
  # instead of playing a card. See RoundsLeft.

  class OptionalActionRound < Instruction

    fancy_accessor :player

    needs :rounds_left

    def initialize(player:)
      super

      self.player = player
    end

    def action
      if rounds_left.extra_round?(player)
        log "%4s gets an extra Action Round." % player

        PlayerActionRound.new(player: player, optional: true)
      else
        log "%4s does not qualify for an extra Action Round." % player
      end
    end

  end
end
