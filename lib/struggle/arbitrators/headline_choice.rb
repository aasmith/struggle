module Arbitrators

  # Waits for a player to choose a card from their hand for the headline phase.
  #
  # An event that is currently prevented, such as NATO, can still be chosen. The
  # other headline might allow it before it happens.
  #
  # The China Card is never in a hand, so it can't be chosen.

  class HeadlineChoice < MoveArbitrator

    fancy_accessor :player

    needs :cards, :hands, :events_in_effect

    def initialize(player:)
      super

      self.player = player
    end

    def accepts?(move)
      choosing_headline?(move) && correct_player?(move) && valid_card?(move)
    end

    def question
      "Choose a headline"
    end

    def possible_instructions
      hands.hand(player).map do |card|
        Instructions::ChooseHeadline.new(player: player, card_ref: card.ref)
      end
    end

    def reason_to_leave_out(card)
      "not a headline"
    end

    def choosing_headline?(move)
      Instructions::ChooseHeadline === move.instruction
    end

    def valid_card?(move)
      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card) &&
        !card.prevent_in_headline? &&
        !restricted?(card)
    end

    def restricted?(card)
      events_in_effect.modifiers(CardRestriction).any? do |restriction|
        !restriction.allows_headline?(card, player)
      end
    end

  end
end
