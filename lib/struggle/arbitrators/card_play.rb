module Arbitrators

  class CardPlay < MoveArbitrator

    include EventRequirements

    fancy_accessor :player, :optional

    needs :china_card, :cards, :guard_resolver, :events_in_effect

    # used for tracking state over two-instruction plays
    attr_accessor :previous_card, :previous_action

    def initialize(player:, optional: false)
      super

      self.player = player

      # Is this an optional play? The player can pass by playing
      # a Noop instruction.
      self.optional = optional
    end

    # Events that are waiting for this action round go first. The player has only
    # chosen what to do with it once, even if that takes two moves.

    def accept(move)
      first_part = !second_part?

      results = super

      first_part ? reactions_to(move) + results : results
    end

    def reactions_to(move)
      events_in_effect.modifiers(ActionRoundReaction).flat_map do |modifier|
        modifier.before_action_round(move.instruction, player)
      end
    end

    # Playing a card doesn't say so by itself, as it only leads to other instructions.

    def log_decision?(move)
      true
    end

    def after_execute(move)
      if noop?(move) || second_part?
        complete
      else
        card = cards.find_by_ref(move.instruction.card_ref)

        if card.side == player.opponent && !space?(move)
          self.previous_card   = move.instruction.card_ref
          self.previous_action = move.instruction.card_action
        else
          complete
        end
      end
    end

    ##
    # Checks the move is valid against numerous conditions.
    #
    # If the player has an empty hand then accept a noop instruction. They may
    # still choose to play the china card, but can never be made to.
    #
    # Otherwise, check the move contains a CardPlay instruction and that the
    # player has the card in hand (or is playable in the case of the china
    # card).
    #
    # Asserts the particular action cannot get the game into an unplayable
    # state. Checks the appropriate action Guard.
    #
    # If the card contains an opponent event, then also verify that two moves
    # are played -- one for an event and one for an operation, in either order
    # and using the same card.
    #
    # If the card contains an opponent event, but is being spaced, then ensure
    # a one part move.
    #
    # If this CardPlay is optional, then allow the player to play as normal
    # or accept a Noop instruction to pass.
    #
    def accepts?(move)
      return false if incorrect_player?(move)
      return false if eventing_china_card?(move)
      return false if operating_scoring_card?(move)
      return false if missing_event_requirements?(move)
      return false if restricted?(move)

      playing_valid_card_allowed_by_guard?(move) ||
        (noop?(move) && !must_play?)
    end

    def question
      return "Play a card" unless second_part?

      "Now use the other half of %s" % cards.find_by_ref(previous_card).name
    end

    # Warns the player if their opponent's event is going to happen as well.

    def describe(move)
      return super unless opponent_event_follows?(move)

      "%s. The %s event happens as well." % [super, player.opponent]
    end

    # Does using the operations of this card mean that the event comes next? It doesn't if
    # the card is spaced, if the event has already happened, or if it is prevented.

    def opponent_event_follows?(move)
      return false if second_part? || !card_play?(move)
      return false if space?(move) || move.instruction.card_action == EVENT

      card = cards.find_by_ref(move.instruction.card_ref)

      card.side == player.opponent && !prevented_events.include?(card)
    end

    def possible_instructions
      plays = second_part? ? second_plays : first_plays

      possible = plays.map do |card_ref, card_action|
        Instructions::PlayCard.new(
          player: player, card_ref: card_ref, card_action: card_action
        )
      end

      [*possible, Instructions::Noop.new]
    end

    # Every card that the player could use, with everything it could be used for.

    def first_plays
      playable = hands.hand(player)
      playable += cards.select(&:china_card?) if china_card.playable_by?(player)

      playable.flat_map do |card|
        card_actions(card).map { |card_action| [card.ref, card_action] }
      end
    end

    # The China Card doesn't have an event, and scoring cards don't have anything else.

    def card_actions(card)
      if card.china_card?
        OPERATIONS
      elsif card.scoring?
        [EVENT]
      else
        OPERATIONS_OR_EVENT
      end
    end

    # The other half of playing an opponent's card.

    def second_plays
      card_actions = previous_action == EVENT ? OPERATIONS - [SPACE] : [EVENT]

      card_actions.map { |card_action| [previous_card, card_action] }
    end

    ##
    # The player must play if this is the second part of a card play. Otherwise,
    # they must play unless this is optional, or their hand is empty.
    #
    def must_play?
      second_part? || !(optional? || hands.hand(player).empty?)
    end

    def playing_valid_card_allowed_by_guard?(move)
      card_play?(move) && valid_card?(move) && guard_allows?(move)
    end

    def card_play?(move)
      Instructions::PlayCard === move.instruction &&
        OPERATIONS_OR_EVENT.include?(move.instruction.card_action)
    end

    def valid_card?(move)
      if second_part?
        same_card_as_previous?(move) && opposing_action?(move)
      else
        card_in_possession?(move)
      end
    end

    # Delegates to the guard if the move is an operation, otherwise returns
    # true.

    def guard_allows?(move)
      if OPERATIONS.include?(move.instruction.card_action)
        guard_resolver.resolve(move).allows?
      else
        true
      end
    end

    def space?(move)
      move.instruction.card_action == :space
    end

    # Does this move complete the other half of a two-part move? Spacing a card
    # prevents its event, so isn't possible once the event has happened.

    def opposing_action?(move)
      action = move.instruction.card_action

      if action == :event
        OPERATIONS.include?(previous_action)
      else
        previous_action == :event && !space?(move)
      end
    end

    def same_card_as_previous?(move)
      previous_card && previous_card == move.instruction.card_ref
    end

    def card_in_possession?(move)
      card = cards.find_by_ref(move.instruction.card_ref)

      if card.china_card?
        china_card.playable_by?(player)
      else
        hands.hand(player).include?(card)
      end
    end

    ##
    # Is this the second part of a two-part move?
    #
    # This is only known for sure once the first move has been executed.
    #
    def second_part?
      previous_card || previous_action
    end


    # Rejects any attempt to play the China Card as an event.

    def eventing_china_card?(move)
      return false unless Instructions::PlayCard === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      card.china_card? && move.instruction.card_action == :event
    end

    # Rejects any attempt to play a scoring card for operations.

    def operating_scoring_card?(move)
      return false unless Instructions::PlayCard === move.instruction

      card = cards.find_by_ref(move.instruction.card_ref)

      card.scoring? && OPERATIONS.include?(move.instruction.card_action)
    end

    # Rejects an event that is prevented, or that needs something else, such as one
    # of the opponent's cards to go with it.
    #
    # The event of an opponent's card is always accepted, even if it will do nothing.
    # It is half of playing the card, so the game would otherwise be stuck.

    def missing_event_requirements?(move)
      return false unless Instructions::PlayCard === move.instruction
      return false unless move.instruction.card_action == EVENT

      card = cards.find_by_ref(move.instruction.card_ref)

      return false if card.side == player.opponent

      !event_requirements_met?(card, player)
    end

    # Explains why the player can't use the event of their own card, if another event
    # prevents it.

    def reason_to_reject(move)
      return unless correct_player?(move) &&
        missing_event_requirements?(move) &&
        card_in_possession?(move)

      prevented_events.reason(cards.find_by_ref(move.instruction.card_ref))
    end

    # Either the card has to wait, or an event says that the player has to use another one.

    def reason_to_leave_out(card)
      if second_part?
        return "%s has to be finished first" % cards.find_by_ref(previous_card).name
      end

      return "face down until next turn" if card.china_card? && !china_card.playable?

      plays = card_actions(card).map do |card_action|
        Instructions::PlayCard.new(
          player: player, card_ref: card.ref, card_action: card_action
        )
      end

      restriction = restrictions.find do |possible|
        plays.none? { |play| possible.allows_play?(play, player) }
      end

      restriction ? restriction.reason : super
    end

    # Rejects a card if an event says that the player has to use another one. Makes
    # no difference to the second part, as the card has already been chosen.

    def restricted?(move)
      return false if second_part? || !card_play?(move)

      restrictions.any? do |restriction|
        !restriction.allows_play?(move.instruction, player)
      end
    end

    def restrictions
      events_in_effect.modifiers(CardRestriction)
    end

    alias optional? optional

  end

end
