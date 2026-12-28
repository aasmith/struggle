require "helper"

module CardEventTests
  class AsiaScoringTest < Struggle::Test

    BATTLEGROUNDS = ["India", "Japan", "North Korea", "Pakistan", "South Korea",
                     "Thailand"]

    def test_presence
      assert_equal 3, score(us: ["Taiwan"])
    end

    def test_southeast_asia_is_included
      assert_equal(-3, score(ussr: ["Vietnam"]))
    end

    def test_domination
      # 7, and 1 for the battleground
      assert_equal(-8, score(ussr: ["Taiwan", "India"]))
    end

    def test_control
      # 9, 6 for the battlegrounds, and 1 for the country next to the opponent.
      # This is North Korea for the US, and Japan for the USSR.
      assert_equal 16,   score(us:   ["Taiwan", *BATTLEGROUNDS])
      assert_equal(-16, score(ussr: ["Taiwan", *BATTLEGROUNDS]))
    end

    def score(**controlled)
      score_region(Events::CardEvents::AsiaScoring, **controlled)
    end

  end
end
