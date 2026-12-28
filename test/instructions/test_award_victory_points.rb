require "helper"

class InstructionTests::AwardVictoryPointsTest < Struggle::Test

  def setup
    @track = VictoryTrack.new
  end

  def test_awards_points
    results = award(US, 5)

    assert_equal 5, @track.points
    assert_empty results, "Nobody has won yet"
  end

  def test_no_winner_at_nineteen_points
    assert_empty award(USSR, 19)
  end

  def test_twenty_points_wins_the_game
    [US, USSR].each do |player|
      @track = VictoryTrack.new

      assert_winner player, award(player, 20)
    end
  end

  def award(player, amount)
    award = Instructions::AwardVictoryPoints.new(player: player, amount: amount)
    award.victory_track = @track

    award.execute
  end

end
