module Events
  module CardEvents

    class IndoPakistaniWar < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Arbitrators::War.new(
                   player: player,
            country_names: %w(India Pakistan),
          war_instruction: Instructions::IndoPakistaniWar
        )

        instructions << Instructions::Discard.new(
          card_ref: "IndoPakistaniWar"
        )

        instructions
      end

    end

  end
end
