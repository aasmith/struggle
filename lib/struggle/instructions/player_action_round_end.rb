module Instructions
  class PlayerActionRoundEnd < Instruction

    fancy_accessor :player

    needs :events_in_effect

    def initialize(player:)
      super

      self.player = player
    end

    def action
      log "%4s Action Round has ended" % player

      events_in_effect.modifiers(ActionRoundReaction).flat_map do |modifier|
        modifier.after_action_round(player)
      end
    end
  end
end
