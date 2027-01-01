require "mutant/minitest/coverage"

# Only used for mutation testing, see mutant.yml.
#
# Tells mutant which tests to run for each mutation. That is all of them, as they take
# less than a second, and a mistake in one class is often noticed by the test for
# another. The random games are left out, as they are much slower.

module CoversEverything

  LIB = File.expand_path("../lib", __dir__)

  # Returns the classes and modules that aren't inside another one, such as Engine or
  # Arbitrators, in the form that mutant expects. The star includes anything inside.

  def self.everything
    @everything ||= Object.constants.
      select { |name| defined_in_lib?(name) }.
      map    { |name| "#{name}*" }
  end

  def self.defined_in_lib?(name)
    file, _ = Object.const_source_location(name)

    file&.start_with?(LIB) && Module === Object.const_get(name)
  end

  # Called by mutant for every test class.

  def resolve_cover_expressions
    return [] if %w(RandomPlayTest TypedGamesTest).include?(name)

    CoversEverything.everything
  end

end

Minitest::Test.extend(CoversEverything)
