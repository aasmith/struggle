module Instructions

  # Shows both players the headlines that have been chosen so far.
  #
  # This is usually once both players have chosen. If only one player has reached
  # Man in Earth Orbit on the space race, then their opponent has to choose and
  # reveal first. See 6.4.4.

  class RevealHeadlines < Instruction

    needs :headlines

    def action
      headlines.reveal.each do |player, card|
        reveal "%4s headlines %s" % [player, card.inspect]
        show card
      end
    end

  end
end
