module Arbitrators

  class RemoveInfluence < ChangeInfluence

    needs :countries

    # Once no more influence can be removed there is nothing left for the player
    # to decide, even if less than the total has been removed. This may be the
    # case before the player has made any moves.

    def complete?
      super || all_possible_influence_removed?
    end

    def accepts?(move)
      Instructions::RemoveInfluence === move.instruction &&
        super &&
        enough_influence?(move)
    end

    # Does the country have as much influence as the player wants to remove?

    def enough_influence?(move)
      country = countries.find(move.instruction.country_name)

      move.instruction.amount <= country.influence(influence)
    end

    def all_possible_influence_removed?
      country_names.none? { |country_name| removable_from?(country_name) }
    end

    # Can at least one more influence be removed from the country?

    def removable_from?(country_name)
      countries.find(country_name).presence?(influence) &&
        !exceeds_limit_for_country?(country_name, 1) &&
        !exceeds_total_countries?(country_name)
    end

  end

end
