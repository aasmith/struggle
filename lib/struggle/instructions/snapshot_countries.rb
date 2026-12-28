module Instructions

  # Keeps a copy of the countries as they are at the start of an action round, or
  # of a player's headline.
  #
  # Influence can only be placed with, or adjacent to, markers that were in place
  # at that point. See 6.1.1, and Ruling #4 (The Iron Lady).

  class SnapshotCountries < Instruction

    needs :countries, :original_countries

    def action
      original_countries.countries = countries.dup
    end

    def needs_raw?
      true
    end
  end
end
