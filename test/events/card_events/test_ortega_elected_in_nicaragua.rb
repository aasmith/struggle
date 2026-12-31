require "helper"

module CardEventTests
  class OrtegaElectedInNicaraguaTest < Struggle::Test

    def setup
      # The USSR will roll a six.
      @game = Game.new(die: ProgrammedDie.new(6))

      %w(Nicaragua Honduras Cuba Panama).each do |name|
        @game.countries.find(name).add_influence(US, 1)
      end

      @game.engine.add_work_item(
        Events::CardEvents::OrtegaElectedInNicaragua.new
      )
    end

    def test_removes_us_influence
      @game.hint

      assert_equal 0, @game.countries.find("Nicaragua").influence(US)
    end

    def test_ussr_gets_a_free_coup_in_a_neighbor
      assert_move_accepted @game, USSR, coup("Honduras")

      honduras = @game.countries.find("Honduras")

      # 6 + 2 ops - double the stability of 2 = 4
      assert_equal 0, honduras.influence(US)
      assert_equal 3, honduras.influence(USSR)

      assert_nil @game.hint, "Should allow a single coup"
      assert_equal 0, @game.military_ops.value(USSR), "Free coups don't count"
    end

    # Brezhnev Doctrine makes the card worth 3.
    def test_free_coup_is_modified
      put_in_effect @game, "BrezhnevDoctrine", by: USSR

      assert_move_accepted @game, USSR, coup("Honduras")

      # 6 + 3 ops - double the stability of 2 = 5
      assert_influence @game, "Honduras", ussr: 4
    end

    def test_free_coup_is_only_for_neighbors
      assert_move_rejected @game, USSR, coup("Panama")
    end

    def test_can_decline_free_coup
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint
    end

    # Cuba is a battleground. The US is responsible for DEFCON, as they played
    # the card.
    def test_us_loses_if_free_coup_sets_defcon_to_one
      @game.phasing_player.player = US
      @game.defcon.set(2)

      assert_move_accepted @game, USSR, coup("Cuba")

      assert_equal USSR, @game.victory.winner
    end

    def coup(country_name)
      Instructions::Coup.new(player: USSR, country_name: country_name)
    end

  end
end
