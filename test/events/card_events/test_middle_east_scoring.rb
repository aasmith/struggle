require "helper"

module CardEventTests
  class MiddleEastScoringTest < Struggle::Test

    BATTLEGROUNDS = ["Egypt", "Iran", "Iraq", "Israel", "Libya", "Saudi Arabia"]

    def test_presence
      assert_equal 3, score(us: ["Lebanon"])
    end

    def test_domination
      # 5, and 1 for the battleground
      assert_equal(-6, score(ussr: ["Lebanon", "Egypt"]))
    end

    def test_control
      # 7, and 6 for the battlegrounds
      assert_equal(-13, score(ussr: ["Lebanon", *BATTLEGROUNDS]))
    end

    def test_only_the_difference_is_awarded
      # USSR domination, 5 + 2. US presence, 3 + 1.
      assert_equal(-3, score(ussr: ["Lebanon", "Egypt", "Libya"], us: ["Israel"]))
    end

    def score(**controlled)
      score_region(Events::CardEvents::MiddleEastScoring, **controlled)
    end

  end
end
