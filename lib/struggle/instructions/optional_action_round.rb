module Instructions

  # An eighth action round for the player, if they qualify. They can pass
  # instead of playing a card.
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
      if reached_space_station? || given_by_event?
        log "%4s gets an extra Action Round." % player

        PlayerActionRound.new(player: player, optional: true)
      else
        log "%4s does not qualify for an extra Action Round." % player
      end
    end

    def reached_space_station?
      space_race.bonus?(player, SpaceRace::SPACE_STATION)
    end

    def given_by_event?
      events_this_turn.modifiers(player, ExtraActionRound).any?
    end
  end
end
