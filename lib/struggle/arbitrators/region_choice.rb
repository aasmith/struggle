module Arbitrators

  # Waits for a player to choose one of the six regions. The choice is made with
  # the given kind of instruction, which decides what happens to the region.

  class RegionChoice < MoveArbitrator

    fancy_accessor :player, :region_instruction

    def initialize(player:, region_instruction:)
      super

      self.player = player
      self.region_instruction = region_instruction
    end

    def question
      "Choose a region"
    end

    def possible_instructions
      REGIONS.map do |region_name|
        region_instruction.new(region_name: region_name)
      end
    end

    def accepts?(move)
      region_instruction === move.instruction &&
        correct_player?(move) &&
        REGIONS.include?(move.instruction.region_name)
    end

  end
end
