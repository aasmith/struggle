require "helper"

module CardEventTests
  class SoutheastAsiaScoringTest < Struggle::Test

    def test_awards_vp
      countries = Countries.new(generate_countries(
        "Burma", "Laos/Cambodia", "Vietnam", "Malaysia", "Indonesia",
        "Philippines", "Thailand"
      ))

      countries.find("Thailand").     add_influence(US,   5)
      countries.find("Vietnam").      add_influence(US,   5)
      countries.find("Laos/Cambodia").add_influence(USSR, 5)
      countries.find("Indonesia").    add_influence(USSR, 5)

      event = Events::CardEvents::SoutheastAsiaScoring.new
      event.countries = countries

      award, _remove = event.execute

      assert_instance_of Instructions::AwardNetVictoryPoints, award
      assert_equal 3, award.points_for(US)
      assert_equal 2, award.points_for(USSR)
    end

    def test_only_us_has_control
      assert_equal 2, score_after_control_of("Thailand", US)
    end

    def test_only_ussr_has_control
      assert_equal(-1, score_after_control_of("Vietnam", USSR))
    end

    def test_nobody_has_control
      assert_equal 0, score_after { }
    end

    def score_after_control_of(country_name, player)
      score_after do |countries|
        countries.find(country_name).add_influence(player, 5)
      end
    end

    # Plays the card in a new game, once the block has set up the board. The
    # score is positive when the US is ahead, and negative for the USSR.
    def score_after
      game = Game.new

      yield game.countries

      game.engine.add_work_item Events::CardEvents::SoutheastAsiaScoring.new
      game.hint

      game.victory_track.score
    end

  end
end
