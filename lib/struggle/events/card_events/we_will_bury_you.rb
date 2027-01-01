module Events
  module CardEvents

    # Degrades DEFCON. The USSR also gains 3 VP in the next US action round, unless
    # the US uses it to play UN Intervention for the event.
    #
    # That can be in the next turn, or never if the game ends first, so this stays
    # in effect until it happens.

    class WeWillBuryYou < Instruction

      EFFECT = "The USSR gets 3 points in the next US action round, unless the US plays " \
               "UN Intervention for the event."

      def action
        instructions = []

        instructions << Instructions::DegradeDefcon.new

        instructions << Instructions::PlaceInEffect.new(
          card_ref: "WeWillBuryYou",
            effect: EFFECT,
          modifier: UnInterventionDemand.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "WeWillBuryYou"
        )

        instructions
      end

      # Waits for the next US action round. The VP is awarded as soon as it's clear
      # that UN Intervention isn't going to be played, so that it always comes
      # before anything the US gains, or the end of the game.

      class UnInterventionDemand

        include ActionRoundReaction

        # These events can lead to another card being played, which might be UN
        # Intervention.
        LEADS_TO_ANOTHER_CARD = %w(
          FiveYearPlan GrainSalesToSoviets MissileEnvy StarWars
        )

        def before_action_round(play, player)
          return [] unless player.us?

          Instructions::PlayCard === play ?
            react_to(play.card_ref, play.card_action) :
            award_vp
        end

        def react_to(card_ref, card_action)
          return award_vp unless card_action == EVENT

          if card_ref == "UnIntervention"
            stop
          elsif LEADS_TO_ANOTHER_CARD.include?(card_ref)
            wait_for_another_card
          else
            award_vp
          end
        end

        def stop
          [
            Instructions::Announce.new(
              message: "UN Intervention stops We Will Bury You."
            ),
            cancel
          ]
        end

        def award_vp
          [
            Instructions::Announce.new(
              message: "UN Intervention was not played, so We Will Bury You applies."
            ),
            Instructions::AwardVictoryPoints.new(player: USSR, amount: 3),
            cancel
          ]
        end

        def wait_for_another_card
          [
            Instructions::PlaceInEffect.new(
              card_ref: "WeWillBuryYou",
                effect: EFFECT,
              modifier: LastChance.new,
              announce: false
            )
          ]
        end

        def cancel
          Instructions::CancelEffect.new(card_ref: "WeWillBuryYou")
        end

      end

      # The US action round has begun, and UN Intervention could still come up.
      #
      # This is over by the end of the round. Only the US can play a card during it,
      # so there's no need to check who the player is.

      class LastChance < UnInterventionDemand

        include CardPlayReaction

        def before_card_played(card, _player, card_action)
          react_to(card.ref, card_action)
        end

        def after_action_round(_player)
          award_vp
        end

      end

    end

  end
end
