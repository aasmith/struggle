# A modifier for events that trap a player, until they roll low enough to escape.
# While they are trapped they can't use their action rounds for anything else. See
# Arbitrators::TrappedCardPlay.

class Trap

  # The trap that the +player+ is in, or nil if they are free.

  def self.for(player, events_in_effect)
    events_in_effect.modifiers(Trap).find { |trap| trap.player == player }
  end

  attr_reader :player, :card_ref

  # The +card_ref+ is the event to cancel once the player has escaped.

  def initialize(player:, card_ref:)
    @player = player
    @card_ref = card_ref
  end

end
