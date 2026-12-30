module Events
  module CardEvents

    class IranIraqWar < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Arbitrators::War.new(
                   player: player,
            country_names: %w(Iran Iraq),
          war_instruction: Invasion
        )

        instructions << Instructions::Remove.new(
          card_ref: "IranIraqWar"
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
