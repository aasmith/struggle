require "helper"

module CardEventTests
  class SouthAmericaScoringTest < Struggle::Test

    BATTLEGROUNDS = ["Argentina", "Brazil", "Chile", "Venezuela"]

    def test_presence
      assert_equal 2, score(us: ["Peru"])
    end

    def test_domination
      # 5, and 1 for the battleground
      assert_equal(-6, score(ussr: ["Peru", "Chile"]))
    end

    def test_control
      # 6, and 4 for the battlegrounds
      assert_equal 10, score(us: ["Peru", *BATTLEGROUNDS])
    end

    def score(**controlled)
      score_region(Events::CardEvents::SouthAmericaScoring, **controlled)
    end

  end
end
