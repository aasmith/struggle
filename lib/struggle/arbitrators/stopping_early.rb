module Arbitrators

  # For arbitrators that spend points one at a time using an +ops_counter+.
  #
  # A player can stop at any time by playing a Noop instruction, but only once
  # they have spent at least one point. The rules don't say if this is allowed.
  # See Pending Rulings in RULINGS.md.

  module StoppingEarly

    def stopping_early?(move)
      noop?(move) && correct_player?(move) && ops_counter.any_spent?
    end

    def noop?(move)
      Instructions::Noop === move.instruction
    end

  end
end
