module Arbitrators

  # Used instead of CardPlay for the action round of a player who is in a Trap.
  #
  # They have to discard a card that is worth enough, which gives them a chance to
  # escape. If they don't have one, then they can only play scoring cards. This is
  # checked again every round.
  #
  # The China Card is never in a hand, so it can't be discarded.

  class TrappedCardPlay < CardPlay

    fancy_accessor :player, :optional, :trap

    needs :ops_modifiers, :rounds_left

    MINIMUM_VALUE = 2

    def initialize(player:, trap:, optional: false)
      super(player: player, optional: optional)

      self.trap = trap
    end

    def accept(move)
      return super unless discard?(move)

      [
        *super,
        Instructions::AttemptEscape.new(player: player, card_ref: trap.card_ref)
      ]
    end

    # A discard is already written to the log by the instruction.

    def log_decision?(move)
      !discard?(move)
    end

    # Neither a discard nor a scoring card has a second part.

    def after_execute(move)
      complete
    end

    def accepts?(move)
      return false if incorrect_player?(move)

      (noop?(move)      && !must_play?) ||
      (discard?(move)   && discards.include?(card(move))) ||
      (card_play?(move) && playing_scoring_card?(move))
    end

    def question
      return "Discard a card to try to escape" if discards.any?

      scoring_cards.any? ? "Play a scoring card" : "Nothing to escape with"
    end

    def possible_instructions
      possible_discards = discards.map do |card|
        Instructions::DiscardFromHand.new(player: player, card_ref: card.ref)
      end

      possible_plays = scoring_cards.map do |card|
        Instructions::PlayCard.new(
          player: player, card_ref: card.ref, card_action: EVENT
        )
      end

      [*possible_discards, *possible_plays, Instructions::Noop.new]
    end

    # The player couldn't use the event even if it wasn't prevented, so that isn't the
    # reason.

    def reason_to_reject(move)
    end

    def reason_to_leave_out(card)
      return "can't be discarded" if card.china_card?

      valuable_cards.include?(card) ? super : "worth too little"
    end

    # The player only passes if there is nothing that they can use, or if this is
    # an extra action round.

    def must_play?
      !optional? && (discards.any? || scoring_cards.any?)
    end

    # A player can't be forced to hold a scoring card (10.1.5), so they don't have
    # to discard if every round that is left is needed for one.

    def playing_scoring_card?(move)
      return false unless move.instruction.card_action == EVENT
      return false unless scoring_cards.include?(card(move))

      discards.empty? || scoring_cards.size >= rounds_left.for(player)
    end

    # The cards that the player can choose to discard. If an event says that they have
    # to use a certain card, then it's only that one. See Ruling #11.
    #
    # They have a free choice if that card isn't worth enough.

    def discards
      required = valuable_cards.select { |card| allowed_by_events?(card) }

      required.any? ? required : valuable_cards
    end

    def valuable_cards
      hands.hand(player).select do |card|
        ops_modifiers.value(card, player) >= MINIMUM_VALUE
      end
    end

    def allowed_by_events?(card)
      discard = Instructions::DiscardFromHand.new(
        player: player, card_ref: card.ref
      )

      restrictions.all? do |restriction|
        restriction.allows_play?(discard, player)
      end
    end

    def scoring_cards
      hands.hand(player).select(&:scoring?)
    end

    def discard?(move)
      Instructions::DiscardFromHand === move.instruction
    end

    def card(move)
      cards.find_by_ref(move.instruction.card_ref)
    end

  end
end
