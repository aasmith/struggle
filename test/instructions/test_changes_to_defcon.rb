require "helper"

# DEFCON matters to everybody, so the log always says when it changes. It's never the
# point of what a player did, such as a coup, so they might not notice otherwise.

class InstructionTests::ChangesToDefconTest < Struggle::Test

  I = Instructions

  def test_every_way_to_change_it
    {
      I::DegradeDefcon.new          => "DEFCON goes from 4 to 3.",
      I::ImproveDefcon.new(amount: 1) => "DEFCON goes from 4 to 5.",
      I::SetDefcon.new(amount: 2)   => "DEFCON goes from 4 to 2."
    }.each do |instruction, line|
      assert_equal [line], lines_from_defcon(4, instruction)
    end
  end

  def test_says_nothing_if_it_stays_the_same
    assert_empty lines_from_defcon(5, I::ImproveDefcon.new(amount: 1))
    assert_empty lines_from_defcon(2, I::SetDefcon.new(amount: 2))
  end

  # It can't go past 5, so it isn't always by as much as an event says.
  def test_says_what_it_really_is
    assert_equal ["DEFCON goes from 4 to 5."],
      lines_from_defcon(4, I::ImproveDefcon.new(amount: 2))
  end

  # Before the end of the game, or it would look as if that came first.
  def test_nuclear_war
    assert_equal "DEFCON goes from 2 to 1.",
      lines_from_defcon(2, I::DegradeDefcon.new).first
  end

  def test_coup_in_a_battleground
    game = Game.new(die: OneSidedDie.new(1))

    lines = lines_from(game) { influence_removed_by_coup game, US, "Cuba" }

    assert_includes lines, "DEFCON goes from 5 to 4."
  end

  def lines_from_defcon(value, instruction)
    game = Game.new
    game.defcon.set value
    game.phasing_player.player = US

    lines_from(game) do
      game.engine.add_work_item instruction
      game.hint
    end
  end

end
