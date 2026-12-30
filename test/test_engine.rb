require "helper"

class TestEngine < Struggle::Test

  I = Instructions

  def test_basic_arbitrator_execution
    arbitrator = MoveAcceptor.new
    move = EmptyMove.new

    e = Engine.new
    e.add_work_item arbitrator

    e.accept move

    assert arbitrator.complete?, "Provided move should satisfy the arbitrator"
    assert move.executed?, "Move should be executed after approval"

    refute e.peek, "Should be nothing left to accept"
    # assert no more requirements
    # assert history has been filled
  end

  def test_arbitrator_stays_on_top_until_completed
    arbitrator = MultiMoveAcceptor.new
    move1 = EmptyMove.new
    move2 = EmptyMove.new

    e = Engine.new
    e.add_work_item arbitrator

    assert_equal arbitrator, e.peek, "Arbitrator should be top of stack"

    e.accept move1

    assert move1.executed?, "Move should be executed"
    refute arbitrator.complete?, "Arbitrator should still need another move"

    assert_equal arbitrator, e.peek, "Arbitrator should still be top of stack"

    e.accept move2

    assert move2.executed?, "Move should be executed"
    assert arbitrator.complete?, "Arbitrator must be complete after 2nd move"

    assert_nil e.peek, "Arbitrator should move off, stack should be empty"
  end

  def test_instructions_execute_automatically
    instruction = EmptyInstruction.new
    arbitrator1 = MoveAcceptor.new
    arbitrator2 = MoveAcceptor.new

    move1 = EmptyMove.new
    move2 = EmptyMove.new

    e = Engine.new
    e.add_work_item arbitrator1, instruction, arbitrator2

    e.accept move1

    assert arbitrator1.complete?, "Should be satisfied by provided move"
    assert instruction.complete?, "Instruction should execute automatically"
    refute arbitrator2.complete?, "Second arbitrator should not be called yet"
    assert move1.executed?,       "Should be executed by first arbitrator"

    e.accept move2

    assert arbitrator2.complete?, "Second arbitrator should accept second move"
    assert move2.executed?, "Should be executed by second arbitrator"

    refute e.peek, "Should be nothing left to accept"
  end

  def test_nested_executables_execute_automatically
    instructions = []

    instruction1 = LambdaInstruction.new { instructions << "ex1" }
    instruction2 = LambdaInstruction.new { instructions << "ex2" }
    nested_instr = NestingInstruction.new(instruction1, instruction2)

    arbitrator = MoveAcceptor.new

    move = EmptyMove.new

    e = Engine.new
    e.add_work_item arbitrator, nested_instr

    e.accept move

    assert move.executed?, "Should be executed by arbitrator"

    assert arbitrator.complete?, "Should be satisfied by move provided"
    assert instruction1.complete?, "Should execute automatically"
    assert instruction2.complete?, "Should execute automatically"
    assert nested_instr.complete?, "Should be satifisfied by children"

    assert_equal %w(ex1 ex2), instructions, "Instructions should be in order"

    refute e.peek, "Should be nothing left to accept"
  end

  def test_nested_executables_dont_need_to_return_an_array
    instructions = []

    child = LambdaInstruction.new { instructions << "child" }

    parent = LambdaInstruction.new do
      instructions << "parent"
      child # return a single instruction -- not an array
    end

    e = Engine.new
    e.add_work_item parent

    e.accept nil

    assert parent.complete?
    assert child.complete?

    assert_equal %w(parent child), instructions
  end

  def test_peek_progresses_execution
    instruction = EmptyInstruction.new

    e = Engine.new
    e.add_work_item instruction

    refute e.peek, "Should be nothing left to accept"

    assert instruction.complete?, "Should execute automatically"

    refute e.peek, "Should be nothing left to accept"
  end

  def test_arbitrators_can_return_instructions
    instructions = []

    instruction1 = LambdaInstruction.new { instructions << "ex1" }
    instruction2 = LambdaInstruction.new { instructions << "ex2" }
    nested_instr = NestingInstruction.new(instruction1, instruction2)

    arbitrator = MoveAcceptor.new

    move = Move.new
    move.player = USSR
    move.instruction = nested_instr

    e = Engine.new
    e.add_work_item arbitrator

    assert_equal arbitrator, e.peek, "Arbitrator should be waiting for a move"

    refute nested_instr.complete?, "Arbitrator should not execute instruction"
    refute instruction1.complete?, "Arbitrator should not execute instruction"
    refute instruction2.complete?, "Arbitrator should not execute instruction"

    e.accept move

    assert nested_instr.complete?, "Arbitrator should execute given a move"
    assert instruction1.complete?, "Arbitrator should execute given a move"
    assert instruction2.complete?, "Arbitrator should execute given a move"

    assert_equal %w(ex1 ex2), instructions, "Instructions should be in order"

    assert arbitrator.complete?
  end

  # A bug in an arbitrator should be noticed, but the player shouldn't get to skip
  # the move that they were meant to make.
  def test_still_waiting_after_an_error_while_checking_a_move
    faulty = FaultyArbitrator.new
    later  = MoveAcceptor.new
    move   = EmptyMove.new

    e = Engine.new
    e.add_work_item faulty, later

    assert_raises(FaultyArbitrator::Fault) { e.accept move }

    refute move.executed?
    assert_equal faulty, e.peek
  end

  def test_halt_abandons_remaining_work
    e = Engine.new

    halt      = LambdaInstruction.new { e.halt }
    abandoned = EmptyInstruction.new

    e.add_work_item halt, abandoned, MoveAcceptor.new

    assert_nil e.peek, "Should be nothing left to accept"

    assert halt.complete?
    refute abandoned.complete?, "Should not execute once halted"
  end

  def test_work_items_are_injected
    item = EmptyInstruction.new
    fake_injector = FakeInjector.new

    e = Engine.new
    e.injector = fake_injector

    e.add_work_item item

    e.accept nil

    assert fake_injector.injected?(item), "Item was not passed to the injector"
  end

  def test_moves_are_injected
    item = EmptyInstruction.new
    move = EmptyMove.new
    fake_injector = FakeInjector.new

    e = Engine.new
    e.injector = fake_injector

    e.add_work_item item
    e.accept move

    assert fake_injector.injected?(move), "Move was not passed to the injector"
  end

  class MoveAcceptor < MoveArbitrator
    def initialize(**args)
      @label = args.delete(:label)
      super()
    end

    def accepts?(move) move end # true if move is not nil
  end

  class FaultyArbitrator < MoveArbitrator
    Fault = Class.new(StandardError)

    def accepts?(move) raise Fault end
  end

  # Only marks itself as complete once it has accepted two moves.
  class MultiMoveAcceptor < MoveArbitrator
    def initialize(**)
      super

      @num_accepted = 0
    end

    def accepts?(move)
      @num_accepted += 1 if move
    end

    def after_execute(move)
      complete if @num_accepted >= 2
    end
  end

  class LambdaInstruction < Instruction
    def initialize(**_, &block)
      super()

      @block = block
    end

    def action
      @block.call
    end
  end

  class NestingInstruction < Instruction
    def initialize(*instructions)
      super()

      unless instructions.all? { |i| WorkItem === i }
        bad = instructions.reject { |i| i.is_a? WorkItem }
        raise "Bad list items: #{bad.inspect}"
      end

      @instructions = instructions
    end

    def action
      @instructions
    end
  end
end

