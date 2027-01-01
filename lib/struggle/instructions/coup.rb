module Instructions
  class Coup < Instruction

    # Arbitrators::Coup sets the +ops_value+, and if the coup is +free+.

    fancy_accessor :player, :country_name, :ops_value, :free

    needs :countries, :die_roll_modifiers, :die, :events_this_turn

    def initialize(player:, country_name:)
      super

      self.player = player
      self.country_name = country_name
      self.ops_value = nil
      self.free = false
    end

    def describe
      "Attempt a coup in %s" % country_name
    end

    def action
      instructions = []

      country   = countries.find(country_name)
      stability = country.stability

      # The game ends before the coup happens, so nothing else matters.
      reason = modifiers(country).filter_map(&:loses_game_because).first
      return lose_game(reason) if reason

      roll = die.roll

      log "Rolls #{roll}"

      roll += die_roll_modifiers.for_coup(player, country)

      log "Roll is modified to #{roll}"
      log "Ops value is #{ops_value}"

      success = ops_value + roll > stability * 2
      margin  = ops_value + roll - stability * 2

      log "Coup #{success ? "succeeds" : "fails" }"

      if success
        instructions.push(*swing_influence(
          country: country,
          player:  player,
          amount:  margin
        ))
      end

      if affects_defcon?(country)
        instructions << Instructions::DegradeDefcon.new
      end

      # Free coups don't count towards military ops.
      unless free
        instructions << Instructions::IncrementMilitaryOps.new(
          player: player,
          amount: ops_value
        )
      end

      instructions
    end

    # Coups in battlegrounds do, unless an event says otherwise.

    def affects_defcon?(country)
      country.battleground? && modifiers(country).all?(&:affects_defcon?)
    end

    def modifiers(country)
      events_this_turn.modifiers(player, CoupModifier).
        select { |modifier| modifier.applies_to?(country) }
    end

    # The player attempting the coup is responsible, even if it isn't their action
    # round.

    def lose_game(reason)
      [
        DeclareWinner.new(
          player: player.opponent,
          reason: "Coup attempted by %s during %s" % [player, reason]
        ),
        EndGame.new
      ]
    end

    # Returns a list of instructions needed to swing influence in
    # +country+ by +amount+ to the +player+'s favour.
    #
    # Reduces opponent influence by the given amount. If the amount
    # is greater than opponent influence, the excess is used to
    # add the player's own influence to the country.

    def swing_influence(country:, player:, amount:)
      raise ArgumentError, "Influence must be >= 1" unless amount >= 1

      opponent_influence = country.influence(player.opponent)

      unless opponent_influence > 0
        raise ArgumentError, "Opponent #{player.opponent} not in #{country}"
      end

      remove = opponent_influence - amount
      excess = remove < 0 ? remove.abs : 0

      instructions = []

      if excess > 0
        instructions << RemoveInfluence.new(
             influence: player.opponent,
                amount: opponent_influence,
          country_name: country.name
        )

        instructions << AddInfluence.new(
             influence: player,
                amount: excess,
          country_name: country.name
        )

      else
        instructions << RemoveInfluence.new(
             influence: player.opponent,
                amount: amount,
          country_name: country.name
        )

      end

      instructions
    end
  end
end
