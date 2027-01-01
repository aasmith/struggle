module Events
  module CardEvents

    # The USSR gains 2 VP every time the US plays a war card, unless it is spaced,
    # or something else cancels the event of the war card.
    #
    # Prevented and cancelled by An Evil Empire.

    class FlowerPower < Instruction

      needs :prevented_events, :current_cards

      def action
        instructions = []

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "FlowerPower",
            effect: "The USSR gets 2 points whenever the US plays a war card, unless " \
                    "it's for the space race.",
          modifier: WarCardProtest.new(prevented_events, current_cards)
        )

        instructions << Instructions::Remove.new(
          card_ref: "FlowerPower"
        )

        instructions
      end

      class WarCardProtest

        include CardPlayReaction

        WAR_CARDS = %w(
          ArabIsraeliWar KoreanWar BrushWar IndoPakistaniWar IranIraqWar
        )

        def initialize(prevented_events, current_cards)
          @prevented_events = prevented_events
          @current_cards = current_cards
        end

        def before_card_played(card, player, card_action)
          return [] unless player.us? && WAR_CARDS.include?(card.ref)
          return [] if card_action == SPACE

          if event_cancelled?(card)
            [
              Instructions::Announce.new(
                message: "The event of %s is cancelled, so Flower Power does not " \
                         "apply." % card.name
              )
            ]
          else
            [
              Instructions::Announce.new(
                message: "%s is a war card, so Flower Power applies." % card.name
              ),
              Instructions::AwardVictoryPoints.new(player: USSR, amount: 2)
            ]
          end
        end

        # Such as Arab-Israeli War after Camp David Accords. See Ruling #9.

        def event_cancelled?(card)
          played_with_un_intervention? || @prevented_events.include?(card)
        end

        # The current cards are only those from this action round. There is no
        # other way to play a second card along with UN Intervention.

        def played_with_un_intervention?
          @current_cards.any? { |card| card.ref == "UnIntervention" }
        end

      end

    end

  end
end
