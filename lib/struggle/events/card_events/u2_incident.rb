module Events
  module CardEvents

    # The USSR gains 1 VP, and another if either player plays UN Intervention for
    # the event later in the turn.

    class U2Incident < Instruction

      def action
        instructions = []

        instructions << Instructions::AwardVictoryPoints.new(
          player: USSR,
          amount: 1
        )

        [US, USSR].each do |player|
          instructions << Instructions::PlaceInEffectThisTurn.new(
            card_ref: "U2Incident",
              player: player,
              effect: "The USSR gets another point if UN Intervention is played for the " \
                      "event this turn.",
            modifier: UnInterventionReaction.new,
            announce: player.us?
          )
        end

        instructions << Instructions::Remove.new(
          card_ref: "U2Incident"
        )

        instructions
      end

      class UnInterventionReaction

        include CardPlayReaction

        # Only happens once, so the event is over for both players.

        def before_card_played(card, _player, card_action)
          return [] unless card.ref == "UnIntervention" && card_action == EVENT

          [
            Instructions::Announce.new(
              message: "UN Intervention was played in the same turn as U2 Incident."
            ),
            Instructions::AwardVictoryPoints.new(player: USSR, amount: 1),
            Instructions::CancelEffect.new(card_ref: "U2Incident")
          ]
        end

      end

    end

  end
end
