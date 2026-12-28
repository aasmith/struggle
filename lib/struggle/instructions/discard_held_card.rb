module Instructions

  # Allows a player to discard one of the cards left in their hand at the end of
  # the turn, if they are the only one to have reached Eagle/Bear has Landed on
  # the space race.
  #
  # Held scoring cards have already been checked by this point.

  class DiscardHeldCard < Instruction

    needs :space_race, :hands

    def action
      player = space_race.bonus_holder(SpaceRace::EAGLE_BEAR_HAS_LANDED)

      return unless player && hands.hand(player).any?

      Arbitrators::DiscardChoice.new(player: player)
    end

  end

end
