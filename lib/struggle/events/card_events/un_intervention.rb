module Events
  module CardEvents

    # Played along with a card that has the opponent's event. The player can use
    # its operations, without the event happening. See RULINGS.md for the finer
    # points.

    class UnIntervention < Instruction

      needs :phasing_player

      def action
        instructions = []

        instructions << OpponentCardPlay.new(player: phasing_player)

        instructions << Instructions::Discard.new(
          card_ref: "UnIntervention"
        )

        instructions
      end

      # Waits for the player to either play one of the opponent's cards for
      # operations, or discard it instead.
      #
      # Nothing disposes of a card that is played for operations until the end of
      # the action round, when it is discarded. See DisposeCurrentCards.

      class OpponentCardPlay < MoveArbitrator

        # Not the space race, see Ruling #6.
        CARD_ACTIONS = [INFLUENCE, COUP, REALIGNMENT]

        fancy_accessor :player

        needs :cards, :hands, :guard_resolver

        def initialize(player:)
          super

          self.player = player
        end

        def before_execute(move)
          log move.instruction.to_s if playing?(move)
        end

        def accepts?(move)
          correct_player?(move) &&
            (playing?(move) || discarding?(move)) &&
            opponent_card_in_hand?(move) &&
            guard_allows?(move)
        end

        def playing?(move)
          Instructions::PlayCard === move.instruction &&
            CARD_ACTIONS.include?(move.instruction.card_action)
        end

        def discarding?(move)
          Instructions::DiscardFromHand === move.instruction
        end

        def opponent_card_in_hand?(move)
          card = cards.find_by_ref(move.instruction.card_ref)

          card.side == player.opponent && hands.hand(player).include?(card)
        end

        # Checks that there is somewhere to use the operations.

        def guard_allows?(move)
          discarding?(move) || guard_resolver.resolve(move).allows?
        end

      end

    end

  end
end
