module Instructions

  # Each player has an action round, starting with the USSR. For an extra one, see
  # OptionalActionRound.

  class ActionRound < Instruction

    fancy_accessor :number

    def initialize(number:)
      super

      self.number = number
    end

    def action
      [
        PlayerActionRound.new(player: USSR),
        PlayerActionRound.new(player: US),
        ActionRoundEnd.new(number: number)
      ]
    end

  end
end
