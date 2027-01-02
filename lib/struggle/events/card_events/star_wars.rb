module Events
  module CardEvents

    # If the US is ahead on the space race, then it chooses a card from the
    # discards, and plays the event. See RULINGS.md for the finer points.

    class StarWars < Instruction

      needs :space_race

      def action
        instructions = []

        if us_ahead_on_space_race?
          instructions << DiscardedEventChoice.new(player: US)

          instructions << Instructions::Remove.new(
            card_ref: "StarWars"
          )

        else
          log "The US is not ahead on the space race, so Star Wars will not " \
              "be executed."

          instructions << Instructions::Discard.new(
            card_ref: "StarWars"
          )
        end

        instructions
      end

      def us_ahead_on_space_race?
        space_race.position(US) > space_race.position(USSR)
      end

      # Waits for the player to play a card from the discards for the event. They
      # can't decline, but there is nothing to choose if no event can be played.

      class DiscardedEventChoice < MoveArbitrator

        include EventRequirements

        fancy_accessor :player

        needs :cards, :discards

        def initialize(player:)
          super

          self.player = player
        end

        def log_decision?(move)
          true
        end

        # The card goes through the player's hand, as that is where cards are
        # played from.

        def accept(move)
          take_card = Instructions::ReclaimCard.new(
              player: player,
            card_ref: move.instruction.card_ref
          )

          [take_card, *super]
        end

        def complete?
          super || discards.none? { |card| playable?(card) }
        end

        def accepts?(move)
          return false unless choosing_event?(move) && correct_player?(move)

          playable?(cards.find_by_ref(move.instruction.card_ref))
        end

        def question
          "Play the event of a card from the discards"
        end

        def possible_instructions
          discards.map do |card|
            Instructions::PlayCard.new(
              player: player, card_ref: card.ref, card_action: EVENT
            )
          end
        end

        # Explains why the event of a card in the discards can't be chosen, if another
        # event prevents it.

        def reason_to_reject(move)
          return unless choosing_event?(move) && correct_player?(move)

          card = cards.find_by_ref(move.instruction.card_ref)

          prevented_events.reason(card) if discards.include?(card)
        end

        def reason_to_leave_out(card)
          "not in the discards"
        end

        def choosing_event?(move)
          Instructions::PlayCard === move.instruction &&
            move.instruction.card_action == EVENT
        end

        def playable?(card)
          discards.include?(card) &&
            !card.scoring? &&
            event_requirements_met?(card, player)
        end

      end

    end

  end
end
