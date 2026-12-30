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

        needs :cards, :discards, :engine

        def initialize(player:)
          super

          self.player = player
        end

        def before_execute(move)
          log move.instruction.to_s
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
          Instructions::PlayCard === move.instruction &&
            move.instruction.card_action == EVENT &&
            correct_player?(move) &&
            playable?(cards.find_by_ref(move.instruction.card_ref))
        end

        def playable?(card)
          discards.include?(card) &&
            !card.scoring? &&
            event_requirements_met?(card, player) &&
            permitted?(card)
        end

        # The event could be prevented, such as NATO. That only stops the player it
        # belongs to, as their opponent can still play the card for operations. So
        # for a USSR event, this asks if the USSR could play it.

        def permitted?(card)
          owner = card.side || player

          engine.permitted? Move.new(
            player: owner,
            instruction: Instructions::PlayCard.new(
              player: owner, card_ref: card.ref, card_action: EVENT
            )
          )
        end

      end

    end

  end
end
