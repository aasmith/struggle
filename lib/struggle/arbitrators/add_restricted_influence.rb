module Arbitrators

  # The player uses operations to place influence. They have to use every point, unless
  # there is nothing left that they can afford. See Ruling #14.

  class AddRestrictedInfluence < MoveArbitrator

    fancy_accessor :player, :influence, :ops_counter

    needs :countries, :original_countries, :events_this_turn

    # Where influence can be placed depends on +original_countries+, which are the
    # countries as they were at the start of the action round, or headline. This
    # prevents influence creep. See Instructions::SnapshotCountries.
    #
    # What it costs depends on +countries+, which are how they are right now.

    def initialize(player:, influence:, ops_counter:)
      super

      self.player = player
      self.influence = influence
      self.ops_counter = ops_counter
    end

    def before_execute(move)
      country = countries.find(move.instruction.country_name)

      # Has to be worked out first, as placing the influence changes the price.
      price = price_of_influence(move.instruction.amount, country)

      ops_counter.accept([country] * price)
    end

    def after_execute(move)
      complete if ops_counter.done?
    end

    # Once nothing is affordable there is nothing left for the player to decide,
    # even if there are still points to spend.

    def complete?
      super || nothing_affordable?
    end

    def accepts?(move)
      add_influence?(move) &&
        correct_player?(move) &&
        valid_country?(move) &&
        valid_influence?(move) &&
        whole_amount?(move) &&
        within_spending_limit?(move)
    end

    # The price in one country doesn't depend on any of the others.

    def enough_left_for?(moves)
      spending = moves.flat_map do |move|
        country = countries.find(move.instruction.country_name)

        [country] * price_of_influence(move.instruction.amount, country)
      end

      ops_counter.accepts?(spending)
    end

    def question
      "Add influence (%s ops left)" % ops_counter.points_left
    end

    def possible_instructions
      countries.map do |country|
        Instructions::AddInfluence.new(
          influence: influence, amount: 1, country_name: country.name
        )
      end
    end

    def nothing_affordable?
      original_countries.none? do |country|
        accessible?(country) && affordable?(1, countries.find(country.name))
      end
    end

    def add_influence?(move)
      Instructions::AddInfluence === move.instruction
    end

    # Is the target a country where influence can be placed in accordance
    # to geographical restrictions?
    #
    # Satisfy one of:
    #
    #  * Does the player have influence in the country?
    #  * Does the player have influence in a neighboring country?
    #  * Is the country adjacent to the player's superpower?
    #
    # None of these help if an event restricts the player from using operations
    # in the region.

    def valid_country?(move)
      accessible? original_countries.find(move.instruction.country_name)
    end

    # The country should be from +original_countries+.

    def accessible?(country)
      return false if restricted?(country)

      return true if country.presence?(player)
      return true if country.adjacent_superpower?(player)

      original_countries.any? do |other|
        other.presence?(player) && country.neighbor?(other)
      end
    end

    def restricted?(country)
      events_this_turn.modifiers(player, InfluenceRestriction).
        any? { |restriction| restriction.restricts?(country) }
    end

    def valid_influence?(move)
      influence == move.instruction.influence
    end

    def within_spending_limit?(move)
      country = countries.find(move.instruction.country_name)

      affordable?(move.instruction.amount, country)
    end

    # Every marker costs at least one point. Working out the price of a huge amount
    # would take far too long, so don't try unless there could be enough points.

    def affordable?(amount, country)
      return false if amount > ops_counter.points_left

      price = price_of_influence(amount, country)

      ops_counter.accepts?([country] * price)
    end

    # The cost of placing this many influence markers in the country. They are
    # placed one at a time, as the price of each one depends on those before it.
    #
    # Uses a copy of the country, so nothing is actually placed.

    def price_of_influence(num_markers, country)
      country = country.dup

      num_markers.times.sum do
        price = country.price_of_influence(influence)

        country.add_influence(influence, 1)

        price
      end
    end

  end

end
