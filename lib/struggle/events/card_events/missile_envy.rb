module Events
  module CardEvents

    # The player exchanges this for their opponent's most valuable card, and uses it
    # right away. The opponent then has to use this one for operations in their next
    # action round. See RULINGS.md for the finer points.

    class MissileEnvy < Instruction

      include NeutralEvent

      needs :hands, :ops_modifiers

      def action
        instructions = []

        candidates = most_valuable_cards(player.opponent)

        if candidates.empty?
          log "%4s has no Operations cards to exchange." % player.opponent

          instructions << Instructions::Discard.new(
            card_ref: "MissileEnvy"
          )

        elsif candidates.one?
          instructions << ExchangeCard.new(
              player: player.opponent,
            card_ref: candidates.first.ref
          )

        else
          instructions << ExchangeChoice.new(
               player: player.opponent,
            card_refs: candidates.map(&:ref)
          )
        end

        instructions
      end

      # Scoring cards aren't Operations cards.

      def most_valuable_cards(holder)
        operations_cards = hands.get(holder).reject(&:scoring?)

        values = operations_cards.group_by do |card|
          ops_modifiers.value(card, holder)
        end

        values.fetch(values.keys.max, [])
      end

      # Waits for the player to decide which of their cards to give up.

      class ExchangeChoice < MoveArbitrator

        fancy_accessor :player, :card_refs

        def initialize(player:, card_refs:)
          super

          self.player = player
          self.card_refs = card_refs
        end

        def accepts?(move)
          ExchangeCard === move.instruction &&
            correct_player?(move) &&
            card_refs.include?(move.instruction.card_ref)
        end

        def question
          "Give a card to the %s" % player.opponent
        end

        def possible_instructions
          card_refs.map do |card_ref|
            ExchangeCard.new(player: player, card_ref: card_ref)
          end
        end

        def reason_to_leave_out(card)
          card.china_card? ? "can't be given up" : "worth less than the others"
        end

      end

      # The +player+ gives up a card, and gets Missile Envy in return. Their
      # opponent uses the card immediately.

      class ExchangeCard < Instruction

        include EventRequirements

        fancy_accessor :player, :card_ref

        needs :cards, :current_cards, :rounds_left

        def initialize(player:, card_ref:)
          super

          self.player = player
          self.card_ref = card_ref
        end

        def describe
          "Give up %s" % cards.find_by_ref(card_ref).name
        end

        def action
          card = cards.find_by_ref(card_ref)

          exchange card

          instructions = []

          instructions << Instructions::PlaceInEffect.new(
            card_ref: "MissileEnvy",
              effect: "The %s has to use Missile Envy for ops in its next action round." %
                      player,
            modifier: Obligation.new(player, hands, rounds_left)
          )

          instructions.push(*use(card, player.opponent))
          instructions
        end

        # Missile Envy is no longer being played, or it would be discarded at the
        # end of the action round.

        def exchange(card)
          missile_envy = cards.find_by_ref("MissileEnvy")

          current_cards.delete(missile_envy)

          hands.remove(player, card)
          hands.add(player, missile_envy)

          reveal "%4s exchanges %s for Missile Envy." % [player, card.name]
          show card
        end

        # Either for operations if it has the opponent's event, or for the event.
        # The operations don't involve playing the card. See Ruling #6 and Ruling
        # #9.

        def use(card, user)
          discard = Instructions::Discard.new(card_ref: card.ref)

          if card.side == user.opponent
            [
              discard,
              Arbitrators::FreeMove.new(player: user, ops: card.ops!)
            ]

          elsif event_requirements_met?(card, user)
            [
              Instructions::PlayCard.new(
                     player: user,
                   card_ref: card.ref,
                card_action: EVENT
              )
            ]

          else
            log prevented_events.reason(card) ||
              "The event of %s can't be played right now." % card.name

            [discard]
          end
        end

      end

      # The player has to use Missile Envy for operations in their next action
      # round, unless it has left their hand by then. If they aren't able to, then
      # they have to use it as soon as they can. See Ruling #11.
      #
      # If they are trapped, then using it means discarding it. Red Scare/Purge can
      # make it worth too little for that.
      #
      # They can't be forced to hold a scoring card (10.1.5), so can play one
      # instead if there won't be another chance. They can also pass an extra
      # action round. This then applies to the round after that.

      class Obligation

        include ActionRoundReaction
        include CardRestriction

        def initialize(player, hands, rounds_left)
          @player = player
          @hands = hands
          @rounds_left = rounds_left
        end

        def allows_play?(play, player)
          !applies_to?(player) ||
            using_missile_envy?(play) ||
            must_play_scoring_card?(play)
        end

        def allows_headline?(card, player)
          !applies_to?(player) || card.ref != "MissileEnvy"
        end

        def reason
          "Missile Envy has to be used first"
        end

        def before_action_round(play, player)
          return [] unless player == @player
          return [] if applies_to?(player) && !using_missile_envy?(play)

          [Instructions::CancelEffect.new(card_ref: "MissileEnvy")]
        end

        def applies_to?(player)
          player == @player &&
            hand.any? { |card| card.ref == "MissileEnvy" }
        end

        # A player can only discard a card in their action round if they are trapped.

        def using_missile_envy?(play)
          case play
          when Instructions::PlayCard
            play.card_ref == "MissileEnvy" &&
              OPERATIONS.include?(play.card_action)
          when Instructions::DiscardFromHand
            play.card_ref == "MissileEnvy"
          end
        end

        # Is every action round that is left needed for a scoring card?

        def must_play_scoring_card?(play)
          scoring_cards = hand.select(&:scoring?)

          scoring_cards.any? { |card| card.ref == play.card_ref } &&
            scoring_cards.size >= @rounds_left.for(@player)
        end

        def hand
          @hands.get(@player)
        end

      end

    end

  end
end
