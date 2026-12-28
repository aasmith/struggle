module Instructions

  # The card is not dealt with here. As with any other operation, that happens at
  # the end of the action round. See DisposeCurrentCards.

  class AttemptSpaceRace < Instruction

    fancy_accessor :player

    needs :die, :space_race

    def initialize(player:)
      super

      self.player = player
    end

    def action
      instructions = []

      roll = die.roll
      roll_range = space_race.entry_requirement(player).roll_range

      log "Roll to advance must be between %s and %s, inclusive." % [
        roll_range.begin, roll_range.end
      ]

      log "%4s rolls %s on space race." % [player, roll]

      space_race.attempt(player) # Register the attempt

      if roll_range.include? roll
        log "%4s advances in the space race." % player

        instructions << Instructions::AdvanceSpaceRace.new(
          player: player,
          amount: 1
        )

      else
        log "%4s fails to advance in the space race." % player
      end

      instructions
    end

  end
end

