##
# Encapsulates playing a card. Returns the appropriate
# instructions/arbitrators for the selected card action.
#
module Instructions
  class PlayCard < Instruction

    fancy_accessor :player, :card_ref, :card_action

    needs :cards, :ops_modifiers, :events, :current_cards, :countries,
          :events_in_effect, :events_this_turn, :prevented_events

    VALID_CARD_ACTIONS = %i(event influence coup realignment space)

    def initialize(player:, card_ref:, card_action:)
      super

      self.player = player
      self.card_ref = card_ref
      self.card_action = card_action

      unless VALID_CARD_ACTIONS.include?(card_action)
        raise "bad card_action #{card_action.inspect}"
      end
    end

    # Says what the card is worth if that matters. The space race only needs it to be
    # worth enough.
    def describe
      purpose = "Play %s for %s" % [card.name, PURPOSES.fetch(card_action)]

      return purpose if [EVENT, SPACE].include?(card_action)

      "%s (%s)" % [purpose, ops_counter.describe(countries)]
    end

    def action
      remove_from_hand = RemoveCardFromHand.new(
          player: player,
        card_ref: card_ref
      )

      add_to_current_cards = AddCurrentCard.new(
        card_ref: card_ref
      )

      instructions = [remove_from_hand, add_to_current_cards]

      instructions.push(*reactions) unless second_half?

      # Delegates to one of the event/influence/coup/realignment/space methods
      # below.

      instructions << send(card_action)
      instructions
    end

    # What do the events that are in effect do about this card being played?
    def reactions
      modifiers = events_in_effect.modifiers(CardPlayReaction) +
                  events_this_turn.modifiers(player, CardPlayReaction)

      modifiers.flat_map do |modifier|
        modifier.before_card_played(card, player, card_action)
      end
    end

    # An opponent's card is played twice: once for the event, and once for
    # operations. It stays in the current cards until the action round is over.
    def second_half?
      current_cards.include?(card)
    end

    # A prevented event can still come up, such as when it's the opponent's card, or a
    # headline. Nothing happens, and the card is discarded.

    def event
      if prevented_events.include?(card)
        log prevented_events.reason(card)

        Discard.new(card_ref: card_ref)
      else
        events.find(card_ref, player: player)
      end
    end

    def influence
      Arbitrators::AddRestrictedInfluence.new(
             player: player,
          influence: player,
        ops_counter: ops_counter
      )
    end

    def coup
      Arbitrators::Coup.new(
             player: player,
        ops_counter: ops_counter
      )
    end

    def realignment
      Arbitrators::Realignment.new(
             player: player,
        ops_counter: ops_counter
      )
    end

    def space
      # Space race is not an arbitrator simply because there isnt anything
      # to arbitrate. Once a player has declared they are space racing, the
      # only thing they can do is attempt a space race, with no further
      # parameters to be provided.
      #
      # The guard (Guards::Space), prevents the space race from being
      # attempted if the player doesnt qualify.

      Instructions::AttemptSpaceRace.new(player: player)
    end

    def card
      cards.find_by_ref(card_ref)
    end

    def ops_counter
      card.ops_counter(ops_modifiers.for(player))
    end

    def to_s
      opponent =
        card.side == player.opponent && card_action == :event ?
        "opponent " : ""

      "%4s plays %s for %s%s" % [
        player, card.inspect, opponent, card_action
      ]
    end

  end
end
