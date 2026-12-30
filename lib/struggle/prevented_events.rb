# Works out which events can't happen because of another one. Either it prevents
# them, or it has to come first. Each card says which events affect it, see Card.
#
# A card can still be played for operations when its event is prevented.

class PreventedEvents

  def initialize(cards, events_in_effect)
    @cards = cards
    @events_in_effect = events_in_effect
  end

  def include?(card)
    !reason(card).nil?
  end

  # Explains to the players why the event of the +card+ can't happen. There isn't a
  # reason if it can.

  def reason(card)
    if prevented?(card)
      "The event of %s is prevented by %s." % [
        card.name, names([card.prevented_by])
      ]
    elsif too_early?(card)
      "%s needs the event of %s first." % [card.name, names(card.needs_event)]
    end
  end

  private

  def prevented?(card)
    @events_in_effect.include?(card.prevented_by)
  end

  # Only one of the events has to have happened.

  def too_early?(card)
    card.needs_event &&
      card.needs_event.none? { |ref| @events_in_effect.include?(ref) }
  end

  def names(card_refs)
    card_refs.map { |ref| @cards.find_by_ref(ref).name }.join(" or ")
  end

end
