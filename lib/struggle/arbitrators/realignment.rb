module Arbitrators

  # The player makes realignment rolls, which cost one point each. They have to use
  # every point, unless there is nowhere left to realign. See Ruling #14.

  class Realignment < MoveArbitrator

    fancy_accessor :player, :ops_counter, :country_names

    needs :countries, :defcon, :country_protections

    def initialize(player:, ops_counter:, country_names: nil)
      super

      self.player = player
      self.ops_counter = ops_counter
      self.country_names = country_names
    end

    def before_execute(move)
      country = countries.find(move.instruction.country_name)

      ops_counter.accept([country])

      log "%4s to realign in %s" % [player, country]
    end

    def after_execute(move)
      complete if ops_counter.done?
    end

    # Once there is nowhere left to realign there is nothing left for the
    # player to decide, even if there are still points to spend.

    def complete?
      super || nowhere_to_realign?
    end

    def accepts?(move)
      realignment?(move) && correct_player?(move) && valid_country?(move)
    end

    def question
      "Roll for realignment (%s left)" % ops_counter.points_left
    end

    def possible_instructions
      allowed_countries.map do |country|
        Instructions::Realignment.new(player: player, country_name: country.name)
      end
    end

    def realignment?(move)
      Instructions::Realignment === move.instruction
    end

    def valid_country?(move)
      country_name = move.instruction.country_name
      country = countries.find(country_name)

      country_whitelisted?(country_name) && realignable?(country)
    end

    # Is the opponent in the country, and is the country free of DEFCON
    # restrictions? Is it unprotected by any event, such as NATO? Can the points that
    # are left be spent there?

    def realignable?(country)
      country.presence?(player.opponent) &&
        !defcon_affects?(country) &&
        !country_protections.protected?(country, player, REALIGNMENT) &&
        ops_counter.accepts?([country])
    end

    def defcon_affects?(country)
      defcon.affects?(country)
    end

    def nowhere_to_realign?
      allowed_countries.none? { |country| realignable?(country) }
    end

    def allowed_countries
      return countries if country_names.nil?

      country_names.map { |country_name| countries.find(country_name) }
    end

    # Is the country on the list of allowed countries?

    def country_whitelisted?(country_name)
      return true if country_names.nil?

      country_names.include?(country_name)
    end
  end

  # A realignment without DEFCON restrictions enforced, for events that allow
  # one somewhere specific, regardless of DEFCON. See also FreeCoup.
  class FreeRealignment < Realignment

    def defcon_affects?(country)
      false
    end
  end
end
