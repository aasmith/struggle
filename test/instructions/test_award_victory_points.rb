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

  # An event can be worth nothing, such as Nuclear Test Ban at DEFCON 2. The log still says
  # so, or it would look as if the event had been forgotten.
  def test_log
    {
      0 => "  US is awarded no Victory Points.",
      1 => "  US is awarded 1 Victory Point.",
      2 => "  US is awarded 2 Victory Points."
    }.each do |amount, line|
      game = Game.new

      lines = lines_from(game) do
        game.engine.add_work_item(
          Instructions::AwardVictoryPoints.new(player: US, amount: amount)
        )

        game.hint
      end

      assert_equal [line], lines
      assert_equal amount, game.victory_track.score
    end
  end

  def award(player, amount)
    award = Instructions::AwardVictoryPoints.new(player: player, amount: amount)
    award.victory_track = @track

    award.execute
  end

end
