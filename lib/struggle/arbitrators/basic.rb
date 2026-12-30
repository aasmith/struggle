module Arbitrators

  # A Basic arbitrator only allows a single move from the list
  # specified in the +allows+ parameter.

  class Basic < MoveArbitrator

    fancy_accessor :player, :allows

    def initialize(player:, allows:)
      super

      self.player = player
      self.allows = allows
    end

    def before_execute(move)
      # Some instructions need to know who chose them. The player doesn't have to
      # say, as it has to be them.
      if move.instruction.respond_to?(:player=)
        move.instruction.player = player
      end
    end

    def after_execute(move)
      complete
    end

    def accepts?(move)
      allowed_move?(move) && correct_player?(move)
    end

    def allowed_move?(move)
      allows.include? move.instruction.class
    end

  end
end
