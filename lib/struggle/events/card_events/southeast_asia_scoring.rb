module Events
  module CardEvents

    class SoutheastAsiaScoring < Instruction

      needs :countries

      # What each country is worth to the player who controls it.

      POINTS = {
        "Burma"         => 1,
        "Laos/Cambodia" => 1,
        "Vietnam"       => 1,
        "Malaysia"      => 1,
        "Indonesia"     => 1,
        "Philippines"   => 1,
        "Thailand"      => 2
      }

      def action
        instructions = []

        vp_awards = [US, USSR].to_h do |player|
          controlled = POINTS.select do |country_name, _|
            countries.find(country_name).controlled_by?(player)
          end

          log explain(player, controlled)

          [player, controlled.values.sum]
        end

        log "Both sides draw in scoring Southeast Asia" if vp_awards.values.uniq.one?

        instructions << Instructions::AwardNetVictoryPoints.new(
          players: vp_awards.keys,
          amounts: vp_awards.values
        )

        instructions << Instructions::Remove.new(
          card_ref: "SoutheastAsiaScoring"
        )

        instructions
      end

      # In the same form as for a region, see ScoreRegion.

      def explain(player, controlled)
        return "%4s scores nothing in Southeast Asia." % player if controlled.empty?

        parts = controlled.map { |country_name, points| "#{points} for #{country_name}" }

        "%4s scores %s in Southeast Asia: %s." % [
          player, controlled.values.sum, parts.join(", ")
        ]
      end

    end

  end
end
