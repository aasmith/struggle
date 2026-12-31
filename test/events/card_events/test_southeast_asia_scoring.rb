require "helper"

module CardEventTests
  class SoutheastAsiaScoringTest < Struggle::Test

    def test_every_country_is_worth_one_except_for_thailand
      %w(Burma Laos/Cambodia Vietnam Malaysia Indonesia
         Philippines).each do |name|
        assert_equal 1, score(us: [name]), name
      end

      assert_equal 2, score(us: ["Thailand"])
    end

    def test_only_ussr_has_control
      assert_equal(-1, score(ussr: ["Vietnam"]))
    end

    # The US has 3, and the USSR has 2.
    def test_both_players_have_control
      assert_equal 1,
        score(us: %w(Thailand Vietnam), ussr: %w(Laos/Cambodia Indonesia))
    end

    def test_nobody_has_control
      assert_equal 0, score
    end

    def test_other_countries_in_asia_do_not_count
      assert_equal 0, score(us: %w(India Japan))
    end

    def score(**controlled)
      score_region(Events::CardEvents::SoutheastAsiaScoring, **controlled)
    end

  end
end
