module Instructions

  # An eighth action round for the player, if they qualify. They can pass instead
  # of playing a card.
  #
  # Qualifying in more than one way still only gives a single action round.

  class OptionalActionRound < Instruction

    fancy_accessor :player

    needs :space_race, :events_this_turn

    def initialize(player:)
      super

      self.player = player
    end

    def action
      if reached_space_station? || north_sea_oil?
        log "%4s gets an extra Action Round." % player

        PlayerActionRound.new(player: player, optional: true)
      else
        log "%4s does not qualify for an extra Action Round." % player
      end
    end

    def reached_space_station?
      space_race.bonus?(player, SpaceRace::SPACE_STATION)
    end

    def north_sea_oil?
      events_this_turn.affecting(player).include?("NorthSeaOil")
    end
  end
end
