module Events
  module CardEvents

    # Sets DEFCON to 2. For the rest of the turn, the opponent loses the game if
    # they attempt a coup. They can cancel this at any time by removing some of
    # their own influence. See RULINGS.md for the finer points.

    class CubanMissileCrisis < Instruction

      include NeutralEvent

      def action
        instructions = []

        instructions << Instructions::SetDefcon.new(amount: 2)

        instructions << Instructions::PlaceInEffectThisTurn.new(
          card_ref: "CubanMissileCrisis",
            player: player.opponent,
          modifier: CoupModifier.new(
            loses_game_because: "Cuban Missile Crisis"
          )
        )

        instructions << Instructions::Remove.new(
          card_ref: "CubanMissileCrisis"
        )

        instructions
      end

      # The player who can't attempt a coup backs down, which cancels the event.

      class RemoveMissiles < Instruction

        include AnytimeMove

        INFLUENCE = 2

        fancy_accessor :player, :country_name

        needs :countries, :events_this_turn

        def initialize(player:, country_name:)
          super

          self.player = player
          self.country_name = country_name
        end

        def allowed?
          in_crisis? &&
            country_names.include?(country_name) &&
            countries.find(country_name).influence(player) >= INFLUENCE
        end

        def in_crisis?
          events_this_turn.affecting(player).include?("CubanMissileCrisis")
        end

        def country_names
          player.ussr? ? ["Cuba"] : ["West Germany", "Turkey"]
        end

        def action
          log "%4s removes missiles from %s. Cuban Missile Crisis is over." % [
            player, country_name
          ]

          [
            Instructions::RemoveInfluence.new(
                 influence: player,
                    amount: INFLUENCE,
              country_name: country_name
            ),
            Instructions::CancelEffect.new(card_ref: "CubanMissileCrisis")
          ]
        end

      end

    end

  end
end
