module Guards
  class Coup < Guard

    needs :countries, :defcon, :observers

    # All countries where the opponent has influence.

    def coupable_countries
      countries.select do |country|
        country.presence?(player.opponent)
      end
    end

    # All countries where a coup by the player is disallowed
    # by DEFCON, per 8.1.5.

    def restricted_countries
      countries.select do |country|
        defcon.affects?(country)
      end
    end

    # Can the given player coup anywhere given current state

    def allows?
      (coupable_countries - restricted_countries).any? do |country|
        permitted? Instructions::Coup.new(
          player: player,
          country_name: country.name
        )
      end
    end

  end
end
