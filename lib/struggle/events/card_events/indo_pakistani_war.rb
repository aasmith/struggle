module Events
  module CardEvents

    class IndoPakistaniWar < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Arbitrators::War.new(
                   player: player,
            country_names: %w(India Pakistan),
          war_instruction: Invasion
        )

        instructions << Instructions::Discard.new(
          card_ref: "IndoPakistaniWar"
        )

        instructions
      end

      class Invasion < Instructions::WarInvasion

        def military_ops;  2    end
        def vp_award;      2    end
        def victory_range; 4..6 end

      end

    end

  end
end
