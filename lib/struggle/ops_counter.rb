# A counter for tracking the spending of ops points by a single player
# during an action round.
#
# The counter works by calculating all variations of available points and the
# restrictions needed for the player to get those points.
#
# The counter should be consulted with a list of countries the player is
# about to play into using the +accepts?+ method.
#
# If the +accepts?+ method returns true, and the player commits to play
# in those countries, then the +accept+ method should be called to update
# the counter internal state.
#
# This pattern should continue until +done?+ returns true.

class OpsCounter

  # Initializes the counter with the basic starting score (usually the
  # operations points on the card) and any active ops points modifiers.

  def initialize(count, ops_modifiers = [])
    @unmodified = count

    conditionals   = ops_modifiers.select(&:conditional?)
    unconditionals = ops_modifiers.select(&:unconditional?)

    @possibles = {}

    # Includes the empty combination, for when no conditions are met.

    0.upto(conditionals.size) do |i|
      conditionals.combination(i).each do |combination|
        @possibles[combination] = resolve(count, unconditionals, combination)
      end
    end
  end

  MAXIMUM = 4
  MINIMUM = 1

  # Works out the value of a card. See Order of resolution in DESIGN.md.
  #
  # The maximum only limits the modifiers that always apply, so a conditional
  # modifier can take the value past it. The minimum applies to the total.

  def resolve(count, unconditionals, conditionals)
    value = [count + sum(unconditionals), MAXIMUM].min

    [value + sum(conditionals), MINIMUM].max
  end

  # Can the player operate in these countries and not exceed their points
  # allocation?

  def accepts?(countries)
    return false if done?

    @possibles.any? do |ops_modifiers, count|
      all_ops_modifiers_qualify?(countries, ops_modifiers, count)
    end
  end

  # Informs the counter of the player's use of points in these countries.
  #
  # Using a point outside a modifier's region loses its bonus for good, so any total
  # that includes it becomes zero. That is why there's no need to remember which
  # countries have been used.

  def accept(countries)
    raise ArgumentError, "Invalid sequence" unless accepts?(countries)

    @possibles.each do |ops_modifiers, count|
      if all_ops_modifiers_qualify?(countries, ops_modifiers, count)
        @possibles[ops_modifiers] -= countries.size
      else
        @possibles[ops_modifiers] = 0
      end
    end
  end

  # Have all points been used?

  def done?
    @possibles.values.all?(&:zero?)
  end

  # The most points that the player could have left. Whether they can use them all
  # depends on where, so use +accepts?+ to find out.

  def points_left
    @possibles.values.max
  end

  # Determines how many ops points are available if all points were to
  # be spent in the specified country. This is useful for determining
  # ops points where points need to be known in advance, rather than
  # tracked. (coups)
  #
  # If there are multiple possibilities, then the highest value is
  # returned.
  #
  # This method only makes sense to call on a freshly initialized
  # instance.

  def value_for_country(country)
    values = []

    @possibles.each do |ops_modifiers, count|
      if ops_modifiers.all? { |m| m.qualifies?([country]) }
        values << count
      end
    end

    values.max or fail "No ops value could be found for #{country.inspect}"
  end

  # Returns the number of points that are available without applying
  # any extra geographical modifiers.
  #
  # Useful for the space race.

  def base_value
    @possibles.fetch([])
  end

  # Describes how many points there are, such as "3 modified ops, or 4 in Asia". They are
  # modified if that isn't what the card says. A bonus for a region is listed separately,
  # as it depends on where the points are used.
  #
  # As with +value_for_country+, only use this on a freshly initialized instance.

  def describe(countries)
    modified = base_value == @unmodified ? "" : "modified "
    plural   = base_value == 1 ? "" : "s"

    *values, last = [
      "#{base_value} #{modified}op#{plural}",
      *regional_values(countries).map { |region, value| "#{value} in #{region}" }
    ]

    values.empty? ? last : "#{values.join(", ")}, or #{last}"
  end

  # How many points there are if they are all used in a region, for the regions that have
  # a bonus. Lowest first, as a region can be inside another one.

  def regional_values(countries)
    regions = @possibles.keys.flatten.map(&:region)

    values = regions.to_h do |region|
      in_region = countries.select { |country| country.in?(region) }

      [region, in_region.map { |country| value_for_country(country) }.min]
    end

    values.sort_by(&:last)
  end

  def sum(ops_modifiers)
    ops_modifiers.map(&:amount).reduce(:+) || 0
  end

  def all_ops_modifiers_qualify?(countries, ops_modifiers, count)
    ops_modifiers.all? { |m| m.qualifies?(countries) } &&
      countries.size <= count
  end
end

