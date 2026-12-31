require "helper"

module CardEventTests
  class JuntaTest < Struggle::Test

    def setup
      # The USSR always rolls a six. In a realignment, the US then rolls a one.
      @game = Game.new(die: ProgrammedDie.new(6, 1, 6, 1))

      @chile    = @game.countries.find("Chile")
      @honduras = @game.countries.find("Honduras")

      @honduras.add_influence(US, 2)

      @game.engine.add_work_item Events::CardEvents::Junta.new

      assert_move_accepted @game, USSR, Instructions::AddInfluence.new(
        influence: USSR, amount: 2, country_name: "Chile"
      )
    end

    def test_places_influence
      assert_equal 2, @chile.influence(USSR)
    end

    def test_free_coup
      assert_move_accepted @game, USSR, Instructions::Coup.new(
        player: USSR, country_name: "Honduras"
      )

      # 6 + 2 ops - double the stability of 2 = 4
      assert_equal 0, @honduras.influence(US)
      assert_equal 2, @honduras.influence(USSR)

      assert_nil @game.hint, "Should allow a single coup"
      assert_equal 0, @game.military_ops.value(USSR), "Free coups don't count"
    end

    # Colombia is in South America.
    def test_free_coup_can_be_in_either_region_but_nowhere_else
      add_us_influence "Colombia", "Angola"

      assert_move_rejected @game, USSR, coup("Angola")
      assert_move_accepted @game, USSR, coup("Colombia")
    end

    # Brezhnev Doctrine makes the card worth 3.
    def test_free_coup_is_modified
      game = Game.new(die: OneSidedDie.new(6))
      game.countries.find("Honduras").add_influence(US, 2)

      put_in_effect game, "BrezhnevDoctrine", by: USSR
      play_event game, "Junta"

      assert_move_accepted game, USSR, add_influence(USSR, "Chile", 2)
      assert_move_accepted game, USSR, coup("Honduras")

      # 6 + 3 ops - double the stability of 2 = 5
      assert_influence game, "Honduras", ussr: 3
    end

    def test_influence_is_all_in_one_country
      game = game_with_event("Junta")

      assert_move_accepted game, USSR, add_influence(USSR, "Cuba")
      assert_move_rejected game, USSR, add_influence(USSR, "Chile")
      assert_move_accepted game, USSR, add_influence(USSR, "Cuba")
    end

    def coup(country_name)
      Instructions::Coup.new(player: USSR, country_name: country_name)
    end

    def test_free_realignment
      assert_move_accepted @game, USSR, realign("Honduras")

      assert_equal 0, @honduras.influence(US)

      assert_nil @game.hint, "Should be nowhere left to realign"
    end

    # The first one decides the region, which doesn't have to be the one where the
    # influence was placed. See Ruling #13.
    def test_realignments_are_all_in_the_same_region
      add_us_influence "Panama", "Peru"

      assert_move_accepted @game, USSR, realign("Honduras")
      assert_move_rejected @game, USSR, realign("Peru")
      assert_move_accepted @game, USSR, realign("Panama")

      assert_nil @game.hint, "Should be worth 2 ops"
    end

    # The free move is optional, but not half of it. See Ruling #14.
    def test_cannot_stop_after_the_first_realignment
      add_us_influence "Panama"

      assert_move_accepted @game, USSR, realign("Honduras")
      assert_move_rejected @game, USSR, Instructions::Noop.new
    end

    def test_realignment_ends_when_there_is_nowhere_left_in_the_region
      add_us_influence "Peru"

      assert_move_accepted @game, USSR, realign("Peru")

      assert_nil @game.hint
      assert_influence @game, "Honduras", us: 2
    end

    def add_us_influence(*country_names)
      country_names.each do |name|
        @game.countries.find(name).add_influence(US, 1)
      end
    end

    def realign(country_name)
      Instructions::Realignment.new(player: USSR, country_name: country_name)
    end

    def test_can_decline_free_move
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_equal 2, @honduras.influence(US)

      assert_nil @game.hint
    end

  end
end
