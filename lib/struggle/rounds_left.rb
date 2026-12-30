# Works out how many action rounds a player has left this turn. Includes the
# current one, and an extra one if they qualify for it right now.

class RoundsLeft

  def initialize(action_round, space_race, events_this_turn)
    @action_round = action_round
    @space_race = space_race
    @events_this_turn = events_this_turn
  end

  def for(player)
    @action_round.left + (extra_round?(player) ? 1 : 0)
  end

  # Qualifying in more than one way still only gives a single extra round.
  def extra_round?(player)
    reached_space_station?(player) || given_by_event?(player)
  end

  def reached_space_station?(player)
    @space_race.bonus?(player, SpaceRace::SPACE_STATION)
  end

  def given_by_event?(player)
    @events_this_turn.modifiers(player, ExtraActionRound).any?
  end

end
