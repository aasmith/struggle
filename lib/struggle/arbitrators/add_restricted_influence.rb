module Arbitrators
  class AddRestrictedInfluence < MoveArbitrator

    include StoppingEarly

    fancy_accessor :player, :influence, :ops_counter

    needs :countries, :original_countries, :events_this_turn

    # The 'working set' for countries during the execution of this
    # arbitrator.
    #
    # The countries snapshot is used for calculating influence cost as
    # placement of influence changes throughout the play.
    #
    # The countries snapshot is updated when adding influence
    # to a country where influence is already placed. This keeps cost
    # calculation accurate as influence quantity changes.

    attr_accessor :countries_snapshot

    # The state of the countries at the start of the action round, or headline.
    # Outside of those, this is when the arbitrator is first invoked instead.
    #
    # Used to detect influence creep.
    #
    # The countries in this list should never be updated.

    undef original_countries
      def original_countries
        @original_countries || @initial_countries
      end

    attr_reader :operation_points_to_deduct

    def initialize(player:, influence:, ops_counter:)
      super

      self.player = player
      self.influence = influence
      self.ops_counter = ops_counter
    end

    def before_execute(move)
      return if noop?(move)

      country = countries.find(move.instruction.country_name)

      @operation_points_to_deduct =
        add_influence_with_price!(move.instruction.amount, country)
    end

    def after_execute(move)
      return complete if noop?(move)

      country = countries.find(move.instruction.country_name)

      sequence = [country] * @operation_points_to_deduct

      ops_counter.accept(sequence)

      complete if ops_counter.done?
    end

    # Once nothing is affordable there is nothing left for the player to decide,
    # even if there are still points to spend.

    def complete?
      super || nothing_affordable?
    end

    def accepts?(move)
      return true if stopping_early?(move)

      add_influence?(move) &&
        correct_player?(move) &&
        valid_country?(move) &&
        valid_influence?(move) &&
        valid_amount?(move) &&
        within_spending_limit?(move)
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

    def valid_amount?(move)
      move.instruction.amount > 0
    end

    def within_spending_limit?(move)
      country = countries.find(move.instruction.country_name)

      affordable?(move.instruction.amount, country)
    end

    def affordable?(amount, country)
      price = price_of_influence(amount, country)

      sequence = [country] * price

      ops_counter.accepts?(sequence)
    end

    # Adds the specified number of influence markers to the country using
    # the current price of influence for each increment.
    #
    # Returns the cost placing influence.
    #
    # Careful, this method has side effects -- actually places influence
    # into the country.

    def add_influence_with_price!(num_markers, country)
      spent = 0

      while num_markers > 0 do
        spent += country.price_of_influence(influence)

        num_markers -= 1
        country.add_influence(influence, 1)
      end

      spent
    end

    # Non-destructive version of 'add_influence_with_price!'.

    def add_influence_with_price(num_markers, country)
      add_influence_with_price!(num_markers, country.dup)
    end

    alias price_of_influence add_influence_with_price

    # Overwrite the countries setter to store snapshots of the countries.
    # Duplicated so that changes are not written back to the game state.
    #
    # The working set always starts from the current state of the board, as
    # influence can be removed between moves. See AnytimeMove. The initial state
    # is only stored once.

    undef countries=
      def countries=(countries)
        self.countries_snapshot = countries.dup
        @initial_countries    ||= countries.dup
      end

    undef countries
    alias countries countries_snapshot

  end

end
