module Events
  module CardEvents

    # Played along with a card that has the opponent's event. The player can use
    # its operations, without the event happening. See RULINGS.md for the finer
    # points.

    class UnIntervention < Instruction

      include NeutralEvent

      # The only card that can be played with it. The player can choose any suitable
      # card from their hand if there isn't one.

      fancy_accessor :card_ref

      def action
        instructions = []

        instructions << OpponentCardPlay.new(player: player, card_ref: card_ref)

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

        fancy_accessor :player, :card_ref

        needs :cards, :hands, :guard_resolver

        def initialize(player:, card_ref:)
          super

          self.player = player
          self.card_ref = card_ref
        end

        # Discarding is already written to the log by the instruction.

        def log_decision?(move)
          playing?(move)
        end

        def accepts?(move)
          correct_player?(move) &&
            (playing?(move) || discarding?(move)) &&
            suitable_card?(move) &&
            opponent_card_in_hand?(move) &&
            guard_allows?(move)
        end

        def question
          "Use a %s card without its event" % player.opponent
        end

        # Each card can be used for operations, or discarded without using them.

        def possible_instructions
          hands.hand(player).flat_map do |card|
            plays = CARD_ACTIONS.map do |card_action|
              Instructions::PlayCard.new(
                player: player, card_ref: card.ref, card_action: card_action
              )
            end

            [
              *plays,
              Instructions::DiscardFromHand.new(player: player, card_ref: card.ref)
            ]
          end
        end

        def reason_to_leave_out(card)
          return "not a %s event" % player.opponent unless card.side == player.opponent

          "only %s can be used" % cards.find_by_ref(card_ref).name
        end

        def suitable_card?(move)
          card_ref.nil? || move.instruction.card_ref == card_ref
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
