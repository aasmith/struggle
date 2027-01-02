module Instructions
  class ScoreRegion < Instruction

    fancy_accessor :region_name

    needs :countries, :events_in_effect, :final_scoring

    # Control of Europe wins the game, instead of being worth any points.

    VP_REWARDS = {
      Europe         => { presence: 3, domination: 7, control: nil },
      Asia           => { presence: 3, domination: 7, control: 9 },
      MiddleEast     => { presence: 3, domination: 5, control: 7 },
      Africa         => { presence: 1, domination: 4, control: 6 },
      CentralAmerica => { presence: 1, domination: 3, control: 5 },
      SouthAmerica   => { presence: 2, domination: 5, control: 6 },
    }

    def initialize(region_name:)
      super

      self.region_name = region_name
    end

    def action
      instructions = []

      region = Region.new(modified_countries)

      if region_name == Europe && region.controlled?
        controller = region.controlled_by?(USSR) ? USSR : US

        instructions << Instructions::DeclareWinner.new(
          player: controller,
          reason: "Control of Europe during scoring"
        )

        instructions << Instructions::EndGame.new

        log "%s controls Europe and gets Automatic Victory" % controller

      else

        rewards  = VP_REWARDS.fetch(region_name)
        vp_award = region.score(**rewards)

        [US, USSR].each do |player|
          log explain(player, region.points(player, **rewards))
        end

        if vp_award
          instructions << Instructions::AwardVictoryPoints.new(
            player: vp_award.player,
            amount: vp_award.amount
          )
        else
          log "Both sides draw in scoring #{region_name}"
        end
      end

      instructions.push(*modifiers.flat_map(&:after_scoring))
      instructions
    end

    # Says what a player scores and why, such as "US scores 4 in Asia: 3 for presence, 1
    # for a battleground (Japan)."

    def explain(player, points)
      return "%4s scores nothing in %s." % [player, region_name] if points.total.zero?

      parts = [
        "#{points.for_level} for #{points.level}",
        *explain_countries(points.battlegrounds, "a battleground", "battlegrounds"),
        *explain_countries(
          points.next_to_enemy, "a country next to the #{player.opponent}",
                                "countries next to the #{player.opponent}"
        )
      ]

      "%4s scores %s in %s: %s." % [player, points.total, region_name, parts.join(", ")]
    end

    # Each of them is worth a point. Nil if there aren't any.

    def explain_countries(countries, one, many)
      return if countries.empty?

      "%s for %s (%s)" % [
        countries.size, countries.one? ? one : many, countries.map(&:name).join(", ")
      ]
    end

    # The countries in the region, after any events have changed how they should
    # be scored.

    def modified_countries
      in_region = countries.select { |c| c.in?(region_name) }

      modifiers.reduce(in_region) do |modified, modifier|
        explanation = modifier.explain(modified)

        log explanation if explanation

        modifier.modify(modified)
      end
    end

    def modifiers
      events_in_effect.modifiers(ScoringModifier).select do |modifier|
        modifier.applies_to?(region_name, final_scoring: final_scoring)
      end
    end

  end
end
