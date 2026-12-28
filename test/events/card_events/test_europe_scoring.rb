require "helper"

module CardEventTests
  class EuropeScoringTest < Struggle::Test

    BATTLEGROUNDS = ["East Germany", "France", "Italy", "Poland",
                     "West Germany"]

    def test_presence
      assert_equal 3, score(us: ["Greece"])
    end

    def test_domination
      # 7, and 1 for the battleground
      assert_equal(-8, score(ussr: ["Greece", "Italy"]))
    end

    def test_countries_next_to_the_opponent
      # 3 for presence, and 1 for each country
      assert_equal(-4, score(ussr: ["Canada"]))
      assert_equal 5,  score(us:   ["Finland", "Romania"])
    end

    def test_control_wins_the_game
      assert_equal US,   winner(us:   ["Greece", *BATTLEGROUNDS])
      assert_equal USSR, winner(ussr: ["Greece", *BATTLEGROUNDS])
    end

    def score(**controlled)
      score_region(Events::CardEvents::EuropeScoring, **controlled)
    end

    def winner(**controlled)
      event = Events::CardEvents::EuropeScoring

      play_with_control(event, **controlled).victory.winner
    end

  end
end
