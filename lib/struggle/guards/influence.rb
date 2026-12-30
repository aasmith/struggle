module Guards

  # A player can always choose to place influence, as this can't leave the game
  # waiting for a move that nobody can make.
  #
  # An event can restrict where it goes, such as Chernobyl. If that leaves nowhere
  # at all, then Arbitrators::AddRestrictedInfluence is complete straight away.

  class Influence < Guard

    def allows?
      true
    end

  end
end
