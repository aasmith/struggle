module CommandLine

  # Shows the countries in a part of the map. Each one has its stability, and then how much
  # influence each player has:
  #
  #   East Germany ⚔       3   .   3⚑
  #
  # The swords are for a battleground, and the flag is for control.

  class Board

    WIDTH = 31

    BATTLEGROUND = "⚔"
    CONTROL      = "⚑"

    HEADING = "%-23s %2s %4s"
    ROW     = "%s %s %s%s"
    NAME    = "%-20s"

    # Every country is in exactly one of these.
    GROUPS = {
      "WESTERN EUROPE"  => [WesternEurope, Europe],
      "EAST AND WEST"   => [EasternEurope, WesternEurope, Europe],
      "EASTERN EUROPE"  => [EasternEurope, Europe],
      "ASIA"            => [Asia],
      "SOUTHEAST ASIA"  => [SoutheastAsia, Asia],
      "MIDDLE EAST"     => [MiddleEast],
      "AFRICA"          => [Africa],
      "CENTRAL AMERICA" => [CentralAmerica],
      "SOUTH AMERICA"   => [SouthAmerica]
    }

    # DEFCON prevents coups and realignment in the +restricted+ regions.

    def initialize(countries, restricted:, style:)
      @countries  = countries
      @restricted = restricted
      @style      = style
    end

    # The lines for one of the groups.

    def group(title)
      regions = GROUPS.fetch(title)

      countries = @countries.select { |c| c.regions.sort == regions.sort }

      [heading(title, regions), *countries.map { |country| row(country) }]
    end

    def heading(title, regions)
      title = "#{title} no coups" if (regions & @restricted).any?

      @style.apply :heading, HEADING % [title, US, USSR]
    end

    def row(country)
      ROW % [
        name(country), country.stability,
        *[US, USSR].map { |player| influence(country, player) }
      ]
    end

    def name(country)
      return NAME % country.name unless country.battleground?

      @style.apply :bold, NAME % "#{country.name} #{BATTLEGROUND}"
    end

    # Nothing is a faint dot, so that what's there stands out.

    def influence(country, player)
      amount = country.influence(player)

      if amount.zero?
        @style.apply :faint, "  . "
      elsif country.controlled_by?(player)
        @style.control(player, "%3s" % amount) +
          @style.control(player, CONTROL, bold: false)
      else
        @style.player player, "%3s " % amount
      end
    end

  end
end
