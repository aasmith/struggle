module Instructions

  # Each player chooses a card in secret. Both are then revealed, and played for
  # the event.
  #
  # If only one player has reached Man in Earth Orbit on the space race, then
  # they get to see their opponent's card before choosing. See 6.4.4.

  class HeadlinePhase < Instruction

    needs :space_race

    def action
      instructions = []

      instructions << SetHeadlinePhase.new(active: true)

      if player_in_orbit
        instructions << choice(player_in_orbit.opponent)
        instructions << RevealHeadlines.new
        instructions << choice(player_in_orbit)
      else
        instructions << choice(USSR)
        instructions << choice(US)
      end

      instructions << RevealHeadlines.new
      instructions << PlayHeadlines.new

      instructions << SetHeadlinePhase.new(active: false)

      instructions
    end

    def choice(player)
      Arbitrators::HeadlineChoice.new(player: player)
    end

    # The only player to have reached Man in Earth Orbit, if there is one.
    def player_in_orbit
      [US, USSR].detect do |player|
        space_race.bonus?(player, SpaceRace::MAN_IN_EARTH_ORBIT)
      end
    end

  end

end
