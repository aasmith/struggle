module Modifiers::Permission

  # Prevents a player from attempting coups or realignments in some countries,
  # even if they are free. For the rest of the game.

  class OperationPreventer < PermissionModifier

    INSTRUCTIONS = {
      COUP        => Instructions::Coup,
      REALIGNMENT => Instructions::Realignment
    }

    attr_reader :player, :operations, :country_names

    def initialize(player:, operations:, country_names:)
      @player = player
      @operations = operations
      @country_names = country_names
    end

    def allows?(move)
      !(Move === move &&
        move.player == player &&
        INSTRUCTIONS.values_at(*operations).include?(move.instruction.class) &&
        country_names.include?(move.instruction.country_name))
    end

  end
end
