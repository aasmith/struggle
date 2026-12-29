module Events
  module CardEvents

    # Degrades DEFCON. The USSR also gains 3 VP in the next US action round, unless
    # the US uses it to play UN Intervention for the event.
    #
    # That can be in the next turn, or never if the game ends first, so this stays
    # in effect until it happens.

    class WeWillBuryYou < Instruction

      def action
        instructions = []

        instructions << Instructions::DegradeDefcon.new(
          cause: self
        )

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "WeWillBuryYou",
          modifier: UnInterventionDemand.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "WeWillBuryYou"
        )

        instructions
      end

      class UnInterventionDemand

        include ActionRoundReaction

        def before_action_round(play, player)
          return [] unless player.us?

          instructions = []

          if un_intervention?(play)
            log "UN Intervention stops We Will Bury You."
          else
            log "UN Intervention was not played, so We Will Bury You applies."

            instructions << Instructions::AwardVictoryPoints.new(
              player: USSR,
              amount: 3
            )
          end

          instructions << Instructions::CancelEffect.new(
            card_ref: "WeWillBuryYou"
          )

          instructions
        end

        def un_intervention?(play)
          Instructions::PlayCard === play &&
            play.card_ref == "UnIntervention" &&
            play.card_action == EVENT
        end

      end

    end

  end
end
