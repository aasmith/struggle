# A pointer class for the countries as they were at the start of the current
# action round, or headline. Points to nothing outside of those.
class OriginalCountries

  fancy_accessor :countries

  def __value__
    countries
  end

end
