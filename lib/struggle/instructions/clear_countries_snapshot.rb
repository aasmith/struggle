module Instructions

  # Clears the copy made by SnapshotCountries. It only applies to a single action
  # round, or to a single headline.

  class ClearCountriesSnapshot < Instruction

    needs :original_countries

    def action
      original_countries.countries = nil
    end

    def needs_raw?
      true
    end
  end
end
