# An arbitrator that fronts multiple arbitrators with a goal of finding
# and proxying for the one arbitrator that accepts a given move.
#
# When a move is made, if exactly one of the multiple arbitrators
# accepts it, then subsequent moves will be routed to that arbitrator
# until it is complete.
#
# If allows_noop is true (default), a Noop will be accepted, and will
# mark the arbitrator complete if no other arbitrator has yet been selected.

module Arbitrators
  class Proxy < MoveArbitrator

    fancy_accessor :player, :choices, :allows_noop, :asking

    attr_reader :selected_arbitrator

    alias allows_noop? allows_noop
    alias arbitrator_selected? selected_arbitrator

    # Use +asking+ for the question, if the ones from the choices don't make sense next to
    # each other.

    def initialize(player:, choices:, allows_noop: true, asking: nil)
      super

      self.player = player
      self.choices = choices
      self.allows_noop = allows_noop
      self.asking = asking
    end

    # The selected arbitrator may become complete without another move, such
    # as when the last move left nowhere to realign.

    def complete?
      super || (arbitrator_selected? && selected_arbitrator.complete?)
    end

    # Would this move be allowed? Asking doesn't select an arbitrator, so the player can
    # still choose any of them.

    def accepts?(move)
      if arbitrator_selected?
        selected_arbitrator.accepts?(move)
      else
        !suitable_arbitrator(move).nil? || valid_noop?(move)
      end
    end

    # The first move selects the arbitrator, so the rest have to be for the same one.

    def enough_left_for?(moves)
      arbitrator = selected_arbitrator || suitable_arbitrator(moves.first)

      arbitrator ? arbitrator.accepts_all?(moves) : moves.one?
    end

    def question
      return selected_arbitrator.question if arbitrator_selected?

      asking || choices.map(&:question).uniq.join(", or ")
    end

    # Before the first move, passing turns down all of the choices.

    def describe_passing
      arbitrator_selected? ? selected_arbitrator.describe_passing : "Decline"
    end

    def possible_instructions
      return selected_arbitrator.possible_instructions if arbitrator_selected?

      possible = choices.flat_map(&:possible_instructions)

      allows_noop? ? [*possible, Instructions::Noop.new] : possible
    end

    # Selects an arbitrator, if this is the first move. There isn't one to select if the
    # player is passing.

    def before_execute(move)
      @selected_arbitrator ||= suitable_arbitrator(move)

      selected_arbitrator.before_execute(move) if arbitrator_selected?
    end

    def after_execute(move)
      if arbitrator_selected?
        selected_arbitrator.after_execute(move)
      else
        complete
      end
    end

    # The only arbitrator that accepts the move, or nil if there are none, or more than
    # one.

    def suitable_arbitrator(move)
      suitable = choices.select { |arbitrator| arbitrator.accepts?(move) }

      suitable.first if suitable.one?
    end

    def valid_noop?(move)
      allows_noop? && noop?(move) && correct_player?(move)
    end

  end
end
