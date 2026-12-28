module Instructions

  # Scores every region once all of the turns have been played, then declares the
  # player who is ahead as the winner. Southeast Asia is only scored as a part of
  # Asia.
  #
  # Reaching 20 VP along the way doesn't win the game, but control of Europe does.
  # Europe is the first to be scored, so nothing else is if that happens.

  class FinalScoring < Instruction

    def action
      instructions = []

      instructions << BeginFinalScoring.new

      REGIONS.each do |region_name|
        instructions << ScoreRegion.new(region_name: region_name)
      end

      instructions << AwardChinaCardHolder.new
      instructions << DeclareLeaderAsWinner.new(reason: "Final Scoring")

      instructions
    end
  end
end
