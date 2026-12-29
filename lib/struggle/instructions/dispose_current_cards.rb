##
# Removes cards from +current_cards+, discarding if needed.
#
# In the case of the China Card, it is handed to the opponent.
#
# As the cards have now been played, this is also when any events that are in
# effect can react to them. See CardPlayReaction.
#
module Instructions
  class DisposeCurrentCards < Instruction
    needs :current_cards, :events_in_effect, :events_this_turn, :phasing_player

    def action
      instructions = []

      current_cards.each do |card|
        remove_from_current_cards = Instructions::RemoveCurrentCard.new(
          card_ref: card.ref
        )

        discard_or_surrender = card.china_card? ?
          Instructions::SurrenderChinaCard.new :
          Instructions::Discard.new(card_ref: card.ref)

        instructions.push remove_from_current_cards, discard_or_surrender
        instructions.push(*reactions(card))
      end

      instructions
    end

    def reactions(card)
      modifiers = events_in_effect.modifiers(CardPlayReaction) +
                  events_this_turn.modifiers(phasing_player, CardPlayReaction)

      modifiers.flat_map do |modifier|
        modifier.after_card_played(card, phasing_player)
      end
    end
  end
end
