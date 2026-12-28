module Instructions

  # Each player chooses a card in secret. Both are then revealed, and played for
  # the event.

  class HeadlinePhase < Instruction

    def action
      instructions = []

      instructions << SetHeadlinePhase.new(active: true)

      instructions << Arbitrators::HeadlineChoice.new(player: USSR)
      instructions << Arbitrators::HeadlineChoice.new(player: US)

      instructions << RevealHeadlines.new
      instructions << PlayHeadlines.new

      instructions << SetHeadlinePhase.new(active: false)

      instructions
    end

  end

end
