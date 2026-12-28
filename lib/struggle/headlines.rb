# The cards chosen for the headline phase. They are kept here, instead of in the
# hand, until they are played.
#
# Neither player should know what the other has chosen until the cards are
# revealed. Until then, inspecting this only shows who has made a choice.

class Headlines

  def initialize
    @cards = {}
    @revealed = Set.new
  end

  # A new choice is always a secret.
  def add(player, card)
    @revealed.delete(player)
    @cards[player] = card
  end

  # The card chosen by +player+, or nil if there isn't one. Either they are yet
  # to choose, or the card has been played or cancelled.
  def get(player)
    @cards[player]
  end

  def remove(player)
    @cards.delete(player)
  end

  # The players, in the order that their cards should be played.
  def playing_order
    @cards.
      map { |player, card| HeadlineCardSelection.new(player, card) }.
      sort.
      map(&:player)
  end

  # Reveals every card chosen so far. Returns the ones that were still a secret,
  # by player.
  def reveal
    secrets = @cards.reject { |player, _| revealed?(player) }

    @revealed.merge(secrets.keys)

    secrets
  end

  def revealed?(player)
    @revealed.include?(player)
  end

  def inspect
    "<Headlines: US: %s, USSR: %s>" % [status(US), status(USSR)]
  end

  def status(player)
    card = get(player)

    return "none" unless card

    revealed?(player) ? card.name : "chosen"
  end

end
