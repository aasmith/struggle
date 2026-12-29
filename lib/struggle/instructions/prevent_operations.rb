module Instructions

  # Prevents a player from attempting coups or realignments in some countries,
  # for the rest of the game.

  class PreventOperations < Instruction

    fancy_accessor :player, :operations, :country_names

    needs :engine

    def initialize(player:, operations:, country_names:)
      super

      self.player = player
      self.operations = operations
      self.country_names = country_names
    end

    def action
      engine.add_permission_modifier(
        Modifiers::Permission::OperationPreventer.new(
                 player: player,
             operations: operations,
          country_names: country_names
        )
      )
    end

  end
end
