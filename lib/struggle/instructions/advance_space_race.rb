module Instructions

  # Advance player on the space race by amount. Only collect the VP
  # award on the final square. Gain or cancel the event at each
  # applicable square. Stops at the end of the track.

  class AdvanceSpaceRace < Instruction

    fancy_accessor :player, :amount

    needs :space_race, :events

    def initialize(player:, amount:)
      super

      self.player = player
      self.amount = amount
    end

    def action
      instructions = []

      spaces = [amount, space_race.spaces_left(player)].min

      return instructions unless spaces > 0

      first_or_second = nil
      new_position    = nil

      spaces.times do
        first_or_second = space_race.advance(player)

        instructions << SpaceRaceAdvancement.new(
          player: player,
          position: new_position = space_race.position(player),
          first_or_second: first_or_second
        )

        event_name = EVENT_REWARDS[new_position]

        if first_or_second == :first && event_name
          instructions << events.find(event_name, :space)
        end
      end

      reward = VP_REWARDS[space_race.position(player)]

      vp = reward.points(first_or_second)

      if vp > 0
        instructions << AwardVictoryPoints.new(player: player, amount: vp)
      end

      instructions
    end

    VpReward = Struct.new(:first, :second) do
      def points(first_or_second)
        send first_or_second
      end
    end

    VP_REWARDS = {
      1 => VpReward.new(2,1),
      3 => VpReward.new(2,0),
      5 => VpReward.new(3,1),
      7 => VpReward.new(4,2),
      8 => VpReward.new(2,0),
    }

    VP_REWARDS.default = VpReward.new(0,0)

    # Nothing happens on reaching 2 (Animal in Space) or 4 (Man in Earth Orbit).
    # Who has those bonuses is worked out from where the players are, when it is
    # needed. See SpaceRace#bonus?.

    EVENT_REWARDS = {
      6 => "DiscardOneHeldCard",
      8 => "EightActionRoundsPerTurn",
    }

  end

end
