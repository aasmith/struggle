require "helper"

class InstructionTests::FinalScoringTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_china_card_holder_is_awarded_one_vp
    @game.china_card.transfer(US)

    score

    assert_equal 1, @game.victory_track.score
    assert_equal US, @game.victory.winner
  end

  # Indonesia is in Southeast Asia, which is only scored as a part of Asia.
  def test_every_region_is_scored_once
    ["Greece", "Indonesia", "Jordan", "Kenya", "Guatemala", "Peru"].
      each { |name| take_control @game, US, name }

    score

    # 3 each for Europe, Asia and the Middle East, 1 each for Africa and Central
    # America, and 2 for South America. The USSR gets 1 for The China Card.
    assert_equal 13 - 1, @game.victory_track.score
  end

  # Europe takes the US past 20 VP, but the USSR is ahead by the end.
  def test_twenty_vp_does_not_end_the_game_early
    @game.victory_track.award(US, 19)

    take_control @game, US, "Greece"

    ["Egypt", "Iran", "Iraq", "Israel", "Libya", "Saudi Arabia", "Jordan",
     "Angola", "South Africa", "Kenya",
     "Cuba", "Guatemala"].each { |name| take_control @game, USSR, name }

    score

    # The US is on 22 after Europe. The USSR then gets 13 for the Middle East, 6
    # for Africa, 5 for Central America, and 1 for The China Card.
    assert_equal 22 - 25, @game.victory_track.score
    assert_equal USSR, @game.victory.winner
    assert_equal "Final Scoring", @game.victory.reason
  end

  def test_control_of_europe_wins_no_matter_the_score
    @game.victory_track.award(US, 19)

    ["East Germany", "France", "Italy", "Poland", "West Germany", "Greece"].
      each { |name| take_control @game, USSR, name }

    score

    assert_equal USSR, @game.victory.winner
    assert_equal "Control of Europe during scoring", @game.victory.reason
  end

  def test_equal_scores_are_a_draw
    # Cancelled out by The China Card.
    @game.victory_track.award(US, 1)

    score

    assert_equal 0, @game.victory_track.score
    assert_nil @game.victory.winner
    assert_equal "Final Scoring", @game.victory.reason
  end

  def score
    @game.engine.add_work_item Instructions::FinalScoring.new

    assert_nil @game.hint
  end

end
