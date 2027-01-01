module Arbitrators
  class FreeMove < MoveArbitrator

    fancy_accessor :player, :ops, :only

    needs :ops_modifiers, :guard_resolver

    VALID_OPERATIONS = %i(influence realignment coup)

    def initialize(player:, ops:, only: VALID_OPERATIONS)
      super

      self.player = player
      self.ops = ops
      self.only = [*only]
    end

    def before_execute(move)
      # Same pre-execution insertion technique as in Arbitrators::Coup

      if move.instruction.respond_to?(:ops_counter=)
        move.instruction.ops_counter =
          OpsCounter.new(ops, ops_modifiers.for(player))
      end
    end

    def accepts?(move)
      correct_player?(move) && acceptable_move?(move)
    end

    def question
      "Use the operations"
    end

    def describe_passing
      "Don't use the operations"
    end

    def possible_instructions
      free_moves = only.map do |operation|
        Instructions::FreeMove.new(player: player, operation: operation)
      end

      [*free_moves, Instructions::Noop.new]
    end

    def acceptable_move?(move)
      free_move?(move) || noop?(move)
    end

    def free_move?(move)
      Instructions::FreeMove === move.instruction &&
        only.include?(move.instruction.operation) &&
        guard_allows?(move)
    end

    # Checks that there is somewhere to use the operation.

    def guard_allows?(move)
      guard_resolver.resolve(move, move.instruction.operation).allows?
    end

  end
end

