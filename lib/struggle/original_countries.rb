# A pointer class for the countries as they were at the start of the current
# action round. Points to nothing outside of an action round.
class OriginalCountries

  fancy_accessor :countries

  def __value__
    countries
  end

end
