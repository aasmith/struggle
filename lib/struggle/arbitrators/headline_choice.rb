module Arbitrators

  # Waits for a player to choose a card from their hand for the headline phase.
  #
  # An event that is currently prevented, such as NATO, can still be chosen. The
  # other headline might allow it before it happens.
  #
  # The China Card is never in a hand, so it can't be chosen.

  class HeadlineChoice < MoveArbitrator

    fancy_accessor :player

    needs :cards, :hands

    def initialize(player:)
      super

      self.player = player
    end

    def accepts?(move)
      choosing_headline?(move) && correct_player?(move) && valid_card?(move)
    end

    def choosing_headline?(move)
      Instructions::ChooseHeadline === move.instruction
    end

    def valid_card?(move)
      card = cards.find_by_ref(move.instruction.card_ref)

      hands.hand(player).include?(card) && !card.prevent_in_headline?
    end

  end
end
