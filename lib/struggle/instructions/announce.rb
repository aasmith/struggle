module Instructions

  # Writes a message to the log. An instruction can write to the log by itself, so this
  # is for modifiers. They aren't given the log, but they can return instructions.

  class Announce < Instruction

    fancy_accessor :message

    def initialize(message:)
      super

      self.message = message
    end

    def action
      log message
    end

  end
end
