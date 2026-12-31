# Changes how a region is scored. Cards provide their own version of this when
# they are placed in effect, and only need to define what is different.

class ScoringModifier

  def applies_to?(region_name, final_scoring:)
    true
  end

  # Returns the countries that should be scored instead. To change one of them,
  # replace it with one of the classes below. The country on the board should
  # never be changed.

  def modify(countries)
    countries
  end

  # Explains to the players what +modify+ does to these countries, or nil if it makes no
  # difference to them.

  def explain(countries)
  end

  # Any instructions to be executed once the region has been scored.

  def after_scoring
    []
  end

  # A country that is scored as if it was a battleground.

  class Battleground < SimpleDelegator
    def battleground?
      true
    end
  end

  # A country that is scored as if nobody controls it.

  class Uncontrolled < SimpleDelegator
    def controlled_by?(player)
      false
    end
  end

end
