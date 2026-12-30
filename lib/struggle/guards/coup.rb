module Guards
  class Coup < Guard

    needs :countries, :defcon, :country_protections

    # All countries where the opponent has influence.

    def coupable_countries
      countries.select do |country|
        country.presence?(player.opponent)
      end
    end

    # All countries where a coup by the player is disallowed, either by DEFCON, per
    # 8.1.5, or by an event, such as NATO.

    def restricted_countries
      countries.select do |country|
        defcon.affects?(country) ||
          country_protections.protected?(country, player, COUP)
      end
    end

    # Can the given player coup anywhere given current state

    def allows?
      (coupable_countries - restricted_countries).any?
    end

  end
end
