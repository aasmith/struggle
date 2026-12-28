module Instructions

  # Plays both headlines, one after the other. The order isn't known until both
  # cards have been chosen.

  class PlayHeadlines < Instruction

    needs :headlines

    def action
      headlines.playing_order.map do |player|
        PlayHeadline.new(player: player)
      end
    end

  end
end
