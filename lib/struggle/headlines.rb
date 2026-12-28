# The cards chosen for the headline phase. They are kept here, instead of in the
# hand, until they are played.
#
# Neither player should know what the other has chosen until both have, so
# inspecting this only shows who has made a choice.

class Headlines

  def initialize
    @cards = {}
  end

  def add(player, card)
    @cards[player] = card
  end

  # The card chosen by +player+, or nil if they are yet to choose.
  def get(player)
    @cards[player]
  end

  def inspect
    "<Headlines: US: %s, USSR: %s>" % [status(US), status(USSR)]
  end

  def status(player)
    get(player) ? "chosen" : "waiting"
  end

end
