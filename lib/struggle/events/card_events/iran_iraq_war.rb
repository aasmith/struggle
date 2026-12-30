module Events
  module CardEvents

    class IranIraqWar < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Arbitrators::War.new(
                   player: player,
            country_names: %w(Iran Iraq),
          war_instruction: Instructions::IranIraqWar
        )

        instructions << Instructions::Remove.new(
          card_ref: "IranIraqWar"
        )

        instructions
      end

    end

  end
end
