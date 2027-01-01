module Events
  module CardEvents

    # Taiwan is scored as a battleground while the US controls it, including in
    # final scoring. It isn't one for any other purpose.
    #
    # Cancelled when the US plays The China Card.

    class FormosanResolution < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "FormosanResolution",
            effect: "Taiwan is scored as a battleground while the US controls it, until " \
                    "the US plays The China Card.",
          modifier: TaiwanIsBattleground.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "FormosanResolution"
        )

        instructions
      end

      class TaiwanIsBattleground < ScoringModifier

        include CardPlayReaction

        def after_card_played(card, player)
          return [] unless card.china_card? && player.us?

          [Instructions::CancelEffect.new(card_ref: "FormosanResolution")]
        end

        def modify(countries)
          countries.map { |c| us_taiwan?(c) ? Battleground.new(c) : c }
        end

        def explain(countries)
          "Taiwan is scored as a battleground." if countries.any? { |c| us_taiwan?(c) }
        end

        def us_taiwan?(country)
          country.name == "Taiwan" && country.controlled_by?(US)
        end

      end

    end

  end
end
