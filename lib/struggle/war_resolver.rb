# Determines the outcome of a war.
#
# The roll is reduced by one for every neighbor that the opponent controls. That
# includes their superpower, if it's next to the country. See Ruling #12.
#
# Assumes access to die and countries.

module WarResolver

  def resolve_war(player:, country_name:, victory_range:,
                  include_target: false)

    opponent = player.opponent

    country   = countries.find(country_name)
    neighbors = country.neighbors.map { |n| countries.find(n) }

    roll = die.roll

    log "%4s rolls %s" % [player, roll]

    roll -= 1 if include_target && country.controlled_by?(opponent)
    roll -= 1 if country.adjacent_superpower?(opponent)
    roll -= neighbors.count { |n| n.controlled_by?(opponent) }

    # Don't go below zero
    roll = [0, roll].max

    log "Roll is reduced to %s" % roll

    victory_range.include? roll
  end

end

