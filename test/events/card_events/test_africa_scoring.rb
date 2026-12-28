require "helper"

module CardEventTests
  class AfricaScoringTest < Struggle::Test

    BATTLEGROUNDS = ["Algeria", "Angola", "Nigeria", "South Africa", "Zaire"]

    def test_presence
      assert_equal 1, score(us: ["Kenya"])
    end

    def test_domination
      # 4, and 1 for the battleground
      assert_equal(-5, score(ussr: ["Kenya", "Nigeria"]))
    end

    def test_control
      # 6, and 5 for the battlegrounds
      assert_equal 11, score(us: ["Kenya", *BATTLEGROUNDS])
    end

    def score(**controlled)
      score_region(Events::CardEvents::AfricaScoring, **controlled)
    end

  end
end
