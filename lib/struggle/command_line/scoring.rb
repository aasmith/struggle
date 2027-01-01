module CommandLine

  # Shows who would gain points if each region was scored right now, including any events
  # that change how it's scored.

  class Scoring

    ROW    = "%-15s %2s %4s %s"
    POINTS = "%7s"

    LEVELS = { none: ".", presence: "P", domination: "D", control: "C" }

    def initialize(game, style:)
      @game  = game
      @style = style
    end

    def lines
      [
        @style.apply(:heading, ROW % ["IF SCORED NOW", US, USSR, POINTS % "VP"]),
        *REGIONS.map { |name| row(name) }
      ]
    end

    def row(name)
      region = region(name)

      ROW % [
        name, *[US, USSR].map { |player| LEVELS.fetch(region.level(player)) },
        points(name, region)
      ]
    end

    # In the colour of whoever gains the points. Control of Europe isn't worth points, as it
    # wins the game.

    def points(name, region)
      if name == Europe && region.controlled?
        player = region.controlled_by?(US) ? US : USSR

        return @style.control(player, POINTS % "WINS")
      end

      award = region.score(**Instructions::ScoreRegion::VP_REWARDS.fetch(name))

      return POINTS % "." unless award

      @style.player(
        award.player, POINTS % "#{award.player} #{award.amount}"
      )
    end

    def region(name)
      countries = @game.countries.select { |country| country.in?(name) }

      modifiers = @game.events_in_effect.modifiers(ScoringModifier).
        select { |modifier| modifier.applies_to?(name, final_scoring: false) }

      Region.new(
        modifiers.reduce(countries) { |all, modifier| modifier.modify(all) }
      )
    end

  end
end
