class Countries

  include Enumerable

  def initialize(data)
    countries = data.map { |row| Country.new(*row) }

    # By name, as they are looked up all the time.
    @countries = countries.to_h { |country| [country.name, country] }
  end

  def initialize_copy(orig)
    @countries = @countries.transform_values(&:dup)
  end

  ##
  # Finds a country by name. This has to be the exact name, as there should only
  # be one way to refer to a country. Otherwise, anything that compares names
  # could be avoided by using a different one.
  #
  # Not finding a country with the given name is considered an error.
  #
  def find(name)
    @countries.fetch(name) do
      raise CountryNotFoundError, "No country found for #{name.inspect}"
    end
  end

  def each(&block)
    @countries.each_value(&block)
  end

  def inspect
    "<Countries ...>"
  end

  CountryNotFoundError = Class.new(RuntimeError)
end

