module Events
  module CardEvents

    class BrushWar < Instruction

      include NeutralEvent

      needs :countries, :events_in_effect

      def action
        instructions = []

        instructions << Arbitrators::War.new(
                   player: player,
            country_names: valid_countries.map(&:name),
          war_instruction: Invasion
        )

        instructions << Instructions::Discard.new(
          card_ref: "BrushWar"
        )

        instructions
      end

      def valid_countries
        valid = countries.select { |c| (1..2).include?(c.stability) }

        events_in_effect.include?("Nato") ?
          valid - european_us_controlled :
          valid
      end

      def european_us_controlled
        countries.select do |country|
          country.in?(Europe) && country.controlled_by?(US)
        end
      end

      class Invasion < Instructions::WarInvasion

        def military_ops;  3    end
        def vp_award;      1    end
        def victory_range; 3..6 end

      end

    end

  end
end
