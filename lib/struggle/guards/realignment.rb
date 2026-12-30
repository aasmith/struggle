module Guards
  class Realignment < Guard

    needs :countries, :defcon, :country_protections

    # All countries where the opponent has influence.

    def realignable_countries
      countries.select do |country|
        country.presence?(player.opponent)
      end
    end

    # All countries where a realignment by the player is disallowed, either by DEFCON
    # or by an event, such as NATO.

    def restricted_countries
      countries.select do |country|
        defcon.affects?(country) ||
          country_protections.protected?(country, player, REALIGNMENT)
      end
    end

    # Can the +player+ execute a realignment somewhere?

    def allows?
      (realignable_countries - restricted_countries).any?
    end

  end
end
