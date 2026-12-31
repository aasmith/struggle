module Instructions

  # Allows a player to discard one of the cards left in their hand at the end of
  # the turn, if they are the only one to have reached Eagle/Bear has Landed on
  # the space race.
  #
  # Held scoring cards have already been checked by this point. If their hand is empty
  # then DiscardChoice doesn't wait for them.

  class DiscardHeldCard < Instruction

    needs :space_race

    def action
      player = space_race.bonus_holder(SpaceRace::EAGLE_BEAR_HAS_LANDED)

      Arbitrators::DiscardChoice.new(player: player) if player
    end

  end

end
