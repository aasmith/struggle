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
            effect: warning(player.opponent),
          modifier: Crisis.new
        )

        instructions << Instructions::Remove.new(
          card_ref: "CubanMissileCrisis"
        )

        instructions
      end

      def warning(player)
        "The %s loses the game if it attempts a coup this turn, unless it removes %s " \
          "influence from %s first." % [
            player, RemoveMissiles::INFLUENCE,
            RemoveMissiles.country_names(player).join(" or ")
          ]
      end

      # The player loses the game if they attempt a coup, unless they remove their
      # missiles first.

      class Crisis < CoupModifier

        include AnytimeOffer

        def initialize
          super(loses_game_because: "Cuban Missile Crisis")
        end

        def possible_instructions(player)
          RemoveMissiles.country_names(player).map do |name|
            RemoveMissiles.new(player: player, country_name: name)
          end
        end

      end

      # The player who can't attempt a coup backs down, which cancels the event.

      class RemoveMissiles < Instruction

        include AnytimeMove

        INFLUENCE = 2

        fancy_accessor :player, :country_name

        needs :countries, :events_this_turn

        # Where the player can have missiles.

        def self.country_names(player)
          player.ussr? ? ["Cuba"] : ["West Germany", "Turkey"]
        end

        def initialize(player:, country_name:)
          super

          self.player = player
          self.country_name = country_name
        end

        def describe
          "Remove %s influence from %s, to end the crisis" % [
            INFLUENCE, country_name
          ]
        end

        def allowed?
          in_crisis? &&
            self.class.country_names(player).include?(country_name) &&
            countries.find(country_name).influence(player) >= INFLUENCE
        end

        def in_crisis?
          events_this_turn.affecting(player).include?("CubanMissileCrisis")
        end

        def action
          log "%4s removes missiles from %s." % [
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
