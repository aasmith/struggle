require "helper"

module CardEventTests
  class IranContraScandalTest < Struggle::Test

    # Neither player has any realignment bonuses, as they have equal influence.

    def test_us_subtracts_one_from_realignment_rolls
      realign US, us_roll: 3, ussr_roll: 3
      assert_influence @game, "Thailand", us: 8, ussr: 9

      realign US, us_roll: 5, ussr_roll: 2
      assert_influence @game, "Thailand", us: 9, ussr: 7
    end

    # There is no minimum, see Ruling #4a.
    def test_us_roll_can_be_less_than_one
      realign US, us_roll: 1, ussr_roll: 1

      assert_influence @game, "Thailand", us: 8, ussr: 9
    end

    def test_us_is_also_affected_when_the_ussr_realigns
      realign USSR, us_roll: 3, ussr_roll: 3

      assert_influence @game, "Thailand", us: 8, ussr: 9
    end

    # The player who is realigning always rolls first.
    def realign(player, us_roll:, ussr_roll:)
      rolls = [us_roll, ussr_roll]
      rolls.reverse! if player.ussr?

      @game = game_with_event(
        "IranContraScandal", die: ProgrammedDie.new(*rolls)
      )

      assert_nil @game.hint

      [US, USSR].each do |superpower|
        @game.countries.find("Thailand").add_influence(superpower, 9)
      end

      @game.engine.add_work_item Instructions::Realignment.new(
        player: player, country_name: "Thailand"
      )

      assert_nil @game.hint
    end

  end
end
