require "helper"

module CardEventTests
  class TearDownThisWallTest < Struggle::Test

    def setup
      # The US will roll a six. In a realignment, the USSR then rolls a one.
      @game = Game.new(die: ProgrammedDie.new(6, 1))

      @bulgaria     = @game.countries.find("Bulgaria")
      @east_germany = @game.countries.find("East Germany")

      @bulgaria.add_influence(USSR, 2)

      @game.engine.add_work_item Events::CardEvents::TearDownThisWall.new
    end

    def test_adds_us_influence_to_east_germany
      @game.hint

      assert_equal 3, @east_germany.influence(US)
    end

    def test_cancels_and_prevents_willy_brandt
      @game.events_in_effect.add "WillyBrandt"

      assert_move_accepted @game, US, Instructions::Noop.new

      refute_includes @game.events_in_effect, "WillyBrandt"

      assert_event_prevented @game, USSR, "WillyBrandt"
    end

    def test_free_coup_ignores_defcon
      @game.defcon.set(2)

      assert_move_accepted @game, US, Instructions::Coup.new(
        player: US, country_name: "Bulgaria"
      )

      # 6 + 3 ops - double the stability of 3 = 3
      assert_equal 0, @bulgaria.influence(USSR)
      assert_equal 1, @bulgaria.influence(US)

      assert_nil @game.hint, "Should allow a single coup"
      assert_equal 0, @game.military_ops.value(US), "Free coups don't count"
    end

    # The USSR is the phasing player, but the US is conducting operations.
    def test_free_coup_uses_the_us_modifiers
      put_in_effect @game, "Containment", by: USSR

      assert_move_accepted @game, US, Instructions::Coup.new(
        player: US, country_name: "Bulgaria"
      )

      # 6 + 4 ops - double the stability of 3 = 4
      assert_equal 0, @bulgaria.influence(USSR)
      assert_equal 2, @bulgaria.influence(US)
    end

    # Containment makes the card worth 4. The rolls are always the same, so nothing is
    # ever removed.
    def test_free_realignment_uses_the_us_modifiers
      game = Game.new(die: OneSidedDie.new(3))
      game.countries.find("Bulgaria").add_influence(USSR, 2)

      put_in_effect game, "Containment", by: US
      play_event game, "TearDownThisWall"

      4.times do
        assert_move_accepted game, US, Instructions::Realignment.new(
          player: US, country_name: "Bulgaria"
        )
      end

      assert_nil game.hint
    end

    def test_free_realignment_ignores_defcon
      @game.defcon.set(2)

      assert_move_accepted @game, US, Instructions::Realignment.new(
        player: US, country_name: "Bulgaria"
      )

      assert_equal 0, @bulgaria.influence(USSR)

      assert_nil @game.hint, "Should be nowhere left to realign"
    end

    def test_free_move_is_only_in_europe
      @game.countries.find("Angola").add_influence(USSR, 1)

      assert_move_rejected @game, US, Instructions::Coup.new(
        player: US, country_name: "Angola"
      )

      assert_move_rejected @game, US, Instructions::Realignment.new(
        player: US, country_name: "Angola"
      )
    end

    def test_can_decline_free_move
      assert_move_accepted @game, US, Instructions::Noop.new

      assert_equal 2, @bulgaria.influence(USSR)

      assert_nil @game.hint
    end

  end
end
