module Events
  module CardEvents

    # The USSR gains 2 VP every time the US plays a war card, unless it is spaced,
    # or something else cancels the event of the war card.
    #
    # Prevented and cancelled by An Evil Empire.

    class FlowerPower < Instruction

      needs :events_in_effect, :current_cards

      def action
        instructions = []

        if events_in_effect.include?("AnEvilEmpire")
          log "An Evil Empire is in effect, Flower Power event will not execute"

          instructions << Instructions::Discard.new(
            card_ref: "FlowerPower"
          )

        else
          instructions << Instructions::PlaceInEffect.new(
            card_ref: "FlowerPower",
            modifier: WarCardProtest.new(events_in_effect, current_cards)
          )

          instructions << Instructions::Remove.new(
            card_ref: "FlowerPower"
          )
        end

        instructions
      end

      class WarCardProtest

        include CardPlayReaction

        WAR_CARDS = %w(
          ArabIsraeliWar KoreanWar BrushWar IndoPakistaniWar IranIraqWar
        )

        def initialize(events_in_effect, current_cards)
          @events_in_effect = events_in_effect
          @current_cards = current_cards
        end

        def before_card_played(card, player, card_action)
          return [] unless player.us? && WAR_CARDS.include?(card.ref)
          return [] if card_action == SPACE

          if event_cancelled?(card)
            log "The event of %s is cancelled, so Flower Power does not apply." %
              card.name

            return []
          end

          log "%s is a war card, so Flower Power applies." % card.name

          [Instructions::AwardVictoryPoints.new(player: USSR, amount: 2)]
        end

        # See Ruling #9.

        def event_cancelled?(card)
          played_with_un_intervention? ||
            card.ref == "ArabIsraeliWar" &&
              @events_in_effect.include?("CampDavidAccords")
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
