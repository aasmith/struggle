module Events
  module CardEvents

    # The US draws a card from the USSR hand at random, and either plays it or
    # returns it. If it's returned, or there are no cards, then the US uses the
    # operations of this card instead. See RULINGS.md for the finer points.

    class GrainSalesToSoviets < Instruction

      needs :hands, :rng

      def action
        instructions = []

        card = hands.get(USSR).sample(random: rng)

        if card
          reveal "Card '%s' has been randomly picked from the USSR hand." % [
            card.name
          ]

          show card

          instructions << DrawnCardPlay.new(
              player: US,
            card_ref: card.ref,
            if_returned: conduct_operations
          )
        else
          log "The USSR has no cards in their hand."

          instructions << conduct_operations
        end

        instructions << Instructions::Discard.new(
          card_ref: "GrainSalesToSoviets"
        )

        instructions
      end

      def conduct_operations
        Arbitrators::FreeMove.new(player: US, ops: 2)
      end

      # Waits for the player to play a card from their opponent's hand, following
      # the same rules as if it was their own. They can return it by playing a Noop
      # instruction.
      #
      # If it has their opponent's event, then they can play UN Intervention from
      # their own hand to go with it.

      class DrawnCardPlay < Arbitrators::CardPlay

        fancy_accessor :player, :card_ref, :if_returned

        needs :countries, :ops_modifiers

        # The player gets the +if_returned+ FreeMove if they don't play the card.

        def initialize(player:, card_ref:, if_returned:)
          super(player: player)

          self.card_ref = card_ref
          self.if_returned = if_returned
        end

        # The card stays in the opponent's hand until it is played.

        def accept(move)
          return [*super, if_returned] if noop?(move)
          return use_with_un_intervention(super) if own_un_intervention?(move)

          take_card = Instructions::RemoveCardFromHand.new(
              player: player.opponent,
            card_ref: card_ref
          )

          [take_card, *super]
        end

        # The +results+ are from playing UN Intervention. It has to be used with this
        # card, even if the player is holding another one that is suitable.

        def use_with_un_intervention(results)
          results.grep(UnIntervention).each { |event| event.card_ref = card_ref }

          [KeepCard.new(player: player, card_ref: card_ref), *results]
        end

        def accepts?(move)
          super || own_un_intervention?(move)
        end

        # Only this card can be played, or UN Intervention to go with it.

        def first_plays
          plays = card_actions(cards.find_by_ref(card_ref)).map do |card_action|
            [card_ref, card_action]
          end

          plays | [["UnIntervention", EVENT]]
        end

        # Is the player using UN Intervention from their own hand to cancel the event
        # of this card? It isn't allowed in the headline phase.

        def own_un_intervention?(move)
          return false if second_part? || headline_phase
          return false unless card_play?(move) && correct_player?(move)
          return false unless move.instruction.card_action == EVENT

          card = cards.find_by_ref(move.instruction.card_ref)

          card.ref == "UnIntervention" &&
            hands.hand(player).include?(card) &&
            cards.find_by_ref(card_ref).side == player.opponent
        end

        def question
          return super if second_part?

          "Play %s from the %s hand" % [
            cards.find_by_ref(card_ref).name, player.opponent
          ]
        end

        def reason_to_leave_out(card)
          return super if second_part?

          "only %s can be used" % cards.find_by_ref(card_ref).name
        end

        def describe_passing
          ops = OpsCounter.new(if_returned.ops, ops_modifiers.for(player))

          "Return the card, and use %s instead" % ops.describe(countries)
        end

        # Can the player return the card? Not once they have begun to play it.

        def must_play?
          second_part?
        end

        def card_in_possession?(move)
          move.instruction.card_ref == card_ref
        end

        # This isn't a new action round, so nothing is waiting for it, or says which
        # card to use.

        def reactions_to(move)
          []
        end

        def restrictions
          []
        end

      end

      # Moves the drawn card to the player's own hand, as that is where cards are
      # played from.

      class KeepCard < Instruction

        fancy_accessor :player, :card_ref

        needs :cards, :hands

        def initialize(player:, card_ref:)
          super

          self.player = player
          self.card_ref = card_ref
        end

        def action
          card = cards.find_by_ref(card_ref)

          hands.remove(player.opponent, card)
          hands.add(player, card)
        end

      end

    end

  end
end
