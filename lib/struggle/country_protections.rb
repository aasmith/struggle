# Finds out if any of the events in effect protect a country from a coup or
# realignment. See CountryProtection.
#
# This is separate from DEFCON, which some events ignore.

class CountryProtections

  def initialize(events_in_effect)
    @events_in_effect = events_in_effect
  end

  def protected?(country, player, operation)
    @events_in_effect.modifiers(CountryProtection).any? do |modifier|
      modifier.protects?(country, player, operation)
    end
  end

end
