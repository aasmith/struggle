module Arbitrators
  class Coup < MoveArbitrator

    fancy_accessor :player, :ops_counter, :country_names

    needs :countries, :defcon, :country_protections

    def initialize(player:, ops_counter:, country_names: nil)
      super

      self.player = player
      self.ops_counter = ops_counter
      self.country_names = country_names
    end

    def before_execute(move)

      # This is the only place we know which country the player is
      # going to coup in. Get the country from the player's instruction,
      # and use it to calculate the ops value. Place that ops value
      # into the instruction.

      country   = countries.find(move.instruction.country_name)
      ops_value = ops_counter.value_for_country(country)

      move.instruction.ops_value = ops_value
      move.instruction.free = free?

      log "%4s to coup in %s" % [player, country]
    end

    def accepts?(move)
      coup?(move) && correct_player?(move) && valid_country?(move)
    end

    def question
      "Attempt a coup (%s)" % ops_counter.describe(countries)
    end

    def possible_instructions
      (country_names || countries.map(&:name)).map do |name|
        Instructions::Coup.new(player: player, country_name: name)
      end
    end

    def coup?(move)
      Instructions::Coup === move.instruction
    end

    def valid_country?(move)
      country_name = move.instruction.country_name
      country = countries.find(country_name)

      # is the country on the list of allowed countries?
      # is the opponent in the country?
      # is the country free of DEFCON restrictions?
      # is the country unprotected by any event, such as NATO?

      country_whitelisted?(country_name) &&
      country.presence?(player.opponent) &&
      !defcon_affects?(country) &&
      !country_protections.protected?(country, player, COUP)
    end

    def defcon_affects?(country)
      defcon.affects?(country)
    end

    def country_whitelisted?(country_name)
      return true if country_names.nil?

      country_names.include?(country_name)
    end

    def free?
      false
    end

  end

  # A coup given by an event, such as Junta. DEFCON restrictions aren't enforced,
  # per 6.3.5, and it doesn't count towards the player's military ops.
  #
  # This isn't for events that let a player conduct operations. See FreeMove.

  class FreeCoup < Coup

    def defcon_affects?(country)
      false
    end

    def free?
      true
    end
  end
end
