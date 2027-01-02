module Events
  module CardEvents

    class Terrorism < Instruction

      include NeutralEvent

      needs :hands, :events_in_effect, :rng

      def action
        instructions = []

        opponent = player.opponent
        qty = double_effect? ? 2 : 1

        cards = hands.get(opponent).sample(qty, random: rng)

        line = "%s %s will be chosen randomly from %s hand and discarded" % [
          qty,
          qty > 1 ? "cards" : "card",
          opponent
        ]

        cards.empty? ? log(line) : reveal(line)

        cards.each do |card|
          instructions << Instructions::DiscardFromHand.new(
              player: opponent,
            card_ref: card.ref
          )
        end

        if cards.size < qty
          log "%s hand doesn't have enough cards to discard." % opponent
        end

        instructions << Instructions::Discard.new(
          card_ref: "Terrorism"
        )

        instructions
      end

      def double_effect?
        player.ussr? &&
          events_in_effect.include?("IranianHostageCrisis")
      end

    end

  end
end
