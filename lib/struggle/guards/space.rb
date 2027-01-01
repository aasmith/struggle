module Guards

  # Ensures the given player hasn't already exceeded their space race cap.
  #
  # Also checks to see if the card op value is enough to qualify.

  class Space < Guard

    needs :ops_modifiers, :cards, :space_race

    def ops
      card = cards.find_by_ref(card_ref)

      card.ops_counter(ops_modifiers.for(player)).base_value
    end

    def has_remaining_attempts?
      space_race.attempts(player) < space_race.allowed_attempts(player)
    end

    def meets_ops_entry_requirement?
      entry_requirement = space_race.entry_requirement(player)

      ops >= entry_requirement.min_ops
    end

    def completed_space_race?
      space_race.complete? player
    end

    def allows?
      !completed_space_race? &&
        has_remaining_attempts? &&
        meets_ops_entry_requirement?
    end
  end

end
