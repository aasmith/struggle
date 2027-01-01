module Arbitrators

  class RemoveInfluence < ChangeInfluence

    needs :countries

    def question
      "Remove %s influence (%s left)" % [influence, remaining_influence]
    end

    def describe_passing
      "Stop removing influence"
    end

    def instruction_class
      Instructions::RemoveInfluence
    end

    def valid_change?(move)
      instruction_class === move.instruction &&
        super &&
        enough_influence?(move)
    end

    # Does the country have as much influence as the player wants to remove?

    def enough_influence?(move)
      country = countries.find(move.instruction.country_name)

      move.instruction.amount <= country.influence(influence)
    end

    # Influence also has to be in the country for it to be removed.

    def changeable?(country_name)
      super && countries.find(country_name).presence?(influence)
    end

  end

end
