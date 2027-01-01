module Arbitrators

  # Allows the given player to optionally improve or degrade DEFCON.
  # Accepts a Noop to pass on changing DEFCON.

  class AdjustDefcon < MoveArbitrator

    fancy_accessor :player

    def initialize(player:)
      super

      self.player = player
    end

    def accepts?(move)
      defcon_move?(move) && correct_player?(move) && valid_amount?(move)
    end

    def question
      "Change DEFCON"
    end

    def describe_passing
      "Leave DEFCON as it is"
    end

    def possible_instructions
      [
        Instructions::ImproveDefcon.new(amount: 1),
        Instructions::DegradeDefcon.new,
        Instructions::Noop.new
      ]
    end

    def defcon_move?(move)
      VALID_INSTRUCTIONS.include?(move.instruction.class)
    end

    # Only improving DEFCON has an amount.

    def valid_amount?(move)
      return true unless move.instruction.respond_to?(:amount)

      whole_amount?(move) && move.instruction.amount == 1
    end

    VALID_INSTRUCTIONS = [
      Instructions::ImproveDefcon,
      Instructions::DegradeDefcon,
      Instructions::Noop
    ]

  end
end
