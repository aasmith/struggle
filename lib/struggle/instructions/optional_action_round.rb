module Instructions

  # An extra action round at the end of the turn, for any player that qualifies.
  # They can pass instead of playing a card.

  class OptionalActionRound < Instruction

    fancy_accessor :number

    needs :space_race

    def initialize(number:)
      super

      self.number = number
    end

    def action
      players = [USSR, US].select { |player| qualifies?(player) }

      if players.any?
        log "%s to get an extra Action Round." % players.join(" & ")

        ActionRound.new(players: players, number: number, optional: true)
      else
        log "Neither player qualifies for an extra Action Round."
      end
    end

    def qualifies?(player)
      space_race.bonus?(player, SpaceRace::SPACE_STATION)
    end
  end
end
