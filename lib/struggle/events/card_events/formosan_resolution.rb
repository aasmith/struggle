module Events
  module CardEvents

    # Taiwan is scored as a battleground while the US controls it, including in
    # final scoring. It isn't one for any other purpose.
    #
    # Cancelled when the US plays The China Card. See SurrenderChinaCard.

    class FormosanResolution < Instruction

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "FormosanResolution",
          modifier: TaiwanIsBattleground.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "FormosanResolution"
        )

        instructions
      end

      class TaiwanIsBattleground < ScoringModifier

        def modify(countries)
          countries.map do |country|
            if country.name == "Taiwan" && country.controlled_by?(US)
              log "Taiwan is scored as a battleground."

              Battleground.new(country)
            else
              country
            end
          end
        end

      end

    end

  end
end
