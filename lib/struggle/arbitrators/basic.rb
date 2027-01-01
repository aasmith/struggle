module Arbitrators

  # A Basic arbitrator only allows a single move from the list
  # specified in the +allows+ parameter.
  #
  # If that includes a Noop, then +passing+ has to describe what it means.

  class Basic < MoveArbitrator

    fancy_accessor :player, :allows, :passing

    def initialize(player:, allows:, passing: nil)
      super

      self.player = player
      self.allows = allows
      self.passing = passing
    end

    def accepts?(move)
      allowed_move?(move) && correct_player?(move)
    end

    def question
      "Choose one"
    end

    # Override this if any of them need more than a player.

    def possible_instructions
      allows.map(&:new)
    end

    def allowed_move?(move)
      allows.include? move.instruction.class
    end

    alias describe_passing passing

  end
end
