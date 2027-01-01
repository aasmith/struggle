module Events
  module CardEvents

    # The next time that the Middle East or Asia is scored, one battleground is
    # subtracted from the USSR. The card is then discarded, even if there was
    # nothing to subtract. It doesn't count for final scoring.

    class ShuttleDiplomacy < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "ShuttleDiplomacy",
            effect: "The next time that the Middle East or Asia is scored, the USSR has " \
                    "one battleground less.",
          modifier: SubtractBattleground.new
        )

        instructions << Instructions::Limbo.new(
          card_ref: "ShuttleDiplomacy"
        )

        instructions
      end

      # The country is scored as if nobody controls it. This means that the USSR
      # can lose presence, but the US can't gain control.

      class SubtractBattleground < ScoringModifier

        def applies_to?(region_name, final_scoring:)
          [MiddleEast, Asia].include?(region_name) && !final_scoring
        end

        def modify(countries)
          chosen = choose_battleground(countries)

          countries.map { |c| c.equal?(chosen) ? Uncontrolled.new(c) : c }
        end

        def explain(countries)
          chosen = choose_battleground(countries)

          "%s is not counted for the USSR." % chosen.name if chosen
        end

        # The US gets to choose, but it only makes a difference if the USSR
        # controls Japan. That is worth another point, as it is next to the US,
        # so there is never a reason to choose anything else.

        def choose_battleground(countries)
          battlegrounds = countries.select do |country|
            country.battleground? && country.controlled_by?(USSR)
          end

          battlegrounds.find { |c| c.adjacent_superpower?(US) } ||
            battlegrounds.first
        end

        def after_scoring
          [
            Instructions::CancelEffect.new(card_ref: "ShuttleDiplomacy"),
            Instructions::DiscardFromLimbo.new(card_ref: "ShuttleDiplomacy")
          ]
        end

      end

    end

  end
end
