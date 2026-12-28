require "helper"

module CardEventTests
  class CentralAmericaScoringTest < Struggle::Test

    BATTLEGROUNDS = ["Cuba", "Mexico", "Panama"]

    def test_presence
      assert_equal 1, score(us: ["Haiti"])
    end

    def test_domination
      # 3, and 1 for the battleground
      assert_equal(-4, score(ussr: ["Haiti", "Panama"]))
    end

    def test_control
      # 5, and 3 for the battlegrounds
      assert_equal 8, score(us: ["Haiti", *BATTLEGROUNDS])

      # Cuba and Mexico are also next to the US, for another 2
      assert_equal(-10, score(ussr: ["Haiti", *BATTLEGROUNDS]))
    end

    def score(**controlled)
      score_region(Events::CardEvents::CentralAmericaScoring, **controlled)
    end

  end
end
