require "helper"

class ArbitratorTests::FreeMoveTest < Struggle::Test

  def setup
    @arb = Arbitrators::FreeMove.new(
      player: US,
         ops: 4,
        only: :coup
    )

    @move = EmptyMove.new(
      player: US,
      instruction: Instructions::FreeMove.new(
           player: US,
        operation: :coup
      )
    )

    @events = EventsThisTurn.new

    @arb.ops_modifiers = OpsModifiers.new(@events)
    @arb.guard_resolver = FixedGuardResolver.new(AgreeableGuard.new)
  end

  def test_invalid_player
    @move.instruction.player = USSR

    refute @arb.accepts?(@move)
  end

  def test_invalid_instruction
    @move.instruction = Class.new

    refute @arb.accepts?(@move)
  end

  def test_invalid_operation
    @move.instruction.operation = :realignment

    refute @arb.accepts?(@move)
  end

  def test_denied_when_guarded
    @arb.guard_resolver = FixedGuardResolver.new(DisagreeableGuard.new)

    refute @arb.accepts?(@move)
  end

  def test_accepts_free_move
    assert @arb.accepts?(@move)
    @arb.accept @move
    assert @arb.complete?
  end

  def test_accepts_noop
    @move.instruction = Instructions::Noop.new

    assert @arb.accepts?(@move)
    @arb.accept @move
    assert @arb.complete?
  end

  def test_adds_ops_counter
    @arb.accept @move

    counter = @move.instruction.ops_counter

    assert counter, "An ops counter should be provided for execution"
    assert_equal 4, counter.base_value, "Ops counter should be untouched"
  end

  def test_ops_are_modified
    @events.add "RedScarePurge", US, OpsModifier.new(amount: -1)

    @arb.accept @move

    assert_equal 3, @move.instruction.ops_counter.base_value
  end

  # Both roll a three, so the US wins by having more influence. Each point is another
  # roll.
  def test_can_be_used_for_realignment
    game = Game.new(die: OneSidedDie.new(3))

    game.countries.find("Angola").add_influence(US,   3)
    game.countries.find("Angola").add_influence(USSR, 2)

    game.engine.add_work_item Arbitrators::FreeMove.new(player: US, ops: 2)

    assert_move_accepted game, US, Instructions::FreeMove.new(
      player: US, operation: REALIGNMENT
    )

    2.times do
      assert_move_accepted game, US, Instructions::Realignment.new(
        player: US, country_name: "Angola"
      )
    end

    assert_influence game, "Angola", us: 3
    assert_nil game.hint
  end

  # The player can turn down the whole move, but not half of it. See Ruling #14.
  def test_every_point_has_to_be_used
    game = Game.new

    game.engine.add_work_item(
      Instructions::SnapshotCountries.new,
      Arbitrators::FreeMove.new(player: US, ops: 2)
    )

    assert_move_accepted game, US, Instructions::FreeMove.new(
      player: US, operation: INFLUENCE
    )

    assert_move_accepted game, US, add_influence(US, "Canada")
    assert_move_rejected game, US, Instructions::Noop.new
    assert_move_accepted game, US, add_influence(US, "Canada")

    assert_nil game.hint
  end

end
