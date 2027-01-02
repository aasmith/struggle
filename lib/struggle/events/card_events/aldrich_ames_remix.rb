module Events
  module CardEvents

    # The US reveals its hand for the rest of the turn, and the USSR chooses one of
    # the cards to be discarded.

    class AldrichAmesRemix < Instruction

      def action
        instructions = []

        instructions << Instructions::RevealHand.new(player: US)

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "AldrichAmesRemix",
            player: US,
            effect: "The US hand is revealed for the rest of the turn.",
          modifier: RevealedHand.new
        )

        instructions << OpponentDiscardChoice.new(player: USSR)

        instructions << Instructions::Remove.new(
          card_ref: "AldrichAmesRemix"
        )

        instructions
      end

      # Waits for the player to choose a card from their opponent's hand. They
      # can't decline, but there is nothing to choose if the hand is empty.

      class OpponentDiscardChoice < MoveArbitrator

        fancy_accessor :player

        needs :cards, :hands

        def initialize(player:)
          super

          self.player = player
        end

        def complete?
          super || hands.hand(player.opponent).empty?
        end

        # The player makes the move, but it's their opponent who is discarding.

        def accepts?(move)
          Instructions::DiscardFromHand === move.instruction &&
            move.player == player &&
            move.instruction.player == player.opponent &&
            in_opponent_hand?(move)
        end

        def question
          "Choose a card for the %s to discard" % player.opponent
        end

        def describe(move)
          "%s from the %s hand" % [super, player.opponent]
        end

        def possible_instructions
          hands.hand(player.opponent).map do |card|
            Instructions::DiscardFromHand.new(
              player: player.opponent, card_ref: card.ref
            )
          end
        end

        def reason_to_leave_out(card)
          "not in the %s hand" % player.opponent
        end

        def in_opponent_hand?(move)
          card = cards.find_by_ref(move.instruction.card_ref)

          hands.hand(player.opponent).include?(card)
        end

      end

    end

  end
end
