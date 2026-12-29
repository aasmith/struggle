class Countries

  include Enumerable

  def initialize(data)
    @countries = data.map do |row|
      Array === row ? Country.new(*row) : row
    end
  end

  def initialize_copy(orig)
    @countries = @countries.map(&:dup)
  end

  ##
  # Finds a country by name. This has to be the exact name, as there should only
  # be one way to refer to a country. Otherwise, anything that compares names
  # could be avoided by using a different one.
  #
  # Not finding a country with the given name is considered an error.
  #
  def find(name)
    @countries.detect { |country| country.name == name } or
      raise CountryNotFoundError, "No country found for #{name.inspect}"
  end

  def each(&block)
    @countries.each(&block)
  end

  def inspect
    "<Countries ...>"
  end

  CountryNotFoundError = Class.new(RuntimeError)
end

