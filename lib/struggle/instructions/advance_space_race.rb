module Instructions

  # Advance player on the space race by amount. Only collect the VP
  # award on the final square. Stops at the end of the track.
  #
  # Nothing happens on reaching a space that has a bonus, apart from saying what
  # it's for. Who has the bonus is worked out from where the players are, when it
  # is needed. See SpaceRace#bonus?.

  class AdvanceSpaceRace < Instruction

    fancy_accessor :player, :amount

    needs :space_race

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

      spaces.times do
        first_or_second = space_race.advance(player)

        log "%4s is %s to reach '%s' (position %s) on the Space Race." % [
          player,
          first_or_second,
          space_race.position_name(player),
          space_race.position(player)
        ]

        explain_bonus
      end

      reward = VP_REWARDS[space_race.position(player)]

      vp = reward.points(first_or_second)

      if vp > 0
        instructions << AwardVictoryPoints.new(player: player, amount: vp)
      end

      instructions
    end

    # Says what the player gets for reaching this space, or what their opponent loses by
    # not being the only one there any more.

    def explain_bonus
      space = space_race.position(player)
      bonus = SpaceRace::BONUSES[space] or return

      if space_race.bonus?(player, space)
        log "Until the #{player.opponent} gets there too, the #{player} can #{bonus}."
      else
        log "The #{player.opponent} can no longer #{bonus}."
      end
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

  end

end
