class Engine

  attr_accessor :injector

  def initialize
    @work_items = Stack.new

    @history = []

    # Provide a default injector that does nothing.
    self.injector = NullInjector.new(nil)
  end

  def add_work_item(*items)
    @work_items.push(*items)
  end

  # Abandons any outstanding work, so there is nothing left to execute, and no
  # more moves to wait for.

  def halt
    @work_items.clear
  end

  # Would this move be accepted? Only checks, so it isn't made.

  def accepts?(move)
    acceptable_moves([move]).any?
  end

  # Which of these moves would be accepted? The same as asking about each of them, but it
  # only works out once what the game is waiting for. That can take a while, such as when
  # it depends on every country.

  def acceptable_moves(moves)
    arbitrator = peek

    return [] unless arbitrator

    moves.select do |move|
      move.fill_in_player

      acceptable_anytime?(move, arbitrator) || acceptable?(move, arbitrator)
    end
  end

  # Is the move what the arbitrator is waiting for?

  def acceptable?(move, arbitrator)
    reject_mistakes(move) { arbitrator.accepts?(move) }
  end

  # Is this something that the player can do before making the move that the
  # arbitrator is waiting for? See AnytimeMove.

  def acceptable_anytime?(move, arbitrator)
    return false unless AnytimeMove === move.instruction

    injector.inject(move.instruction)

    reject_mistakes(move) do
      arbitrator.correct_player?(move) && move.instruction.allowed?
    end
  end

  # A country or card that doesn't exist is a mistake by the player, so the move
  # should be rejected like any other.

  def reject_mistakes(move)
    yield

  rescue Countries::CountryNotFoundError, Cards::CardNotFoundError => error
    move.rejected_because = error.message
    false
  end

  # Works through the stack until there is an arbitrator that needs another move.
  #
  # An arbitrator stays on the stack until it is complete. Checking a move doesn't
  # change anything, so if that raises an error then the game is still waiting for
  # the same thing.
  #
  # A rejected move isn't written to the log, as it could name a card in the player's
  # hand. See Move#rejected_because.

  def accept(move)
    d "ENTERING STACK LOOP"

    if move
      move.fill_in_player
      move.rejected_because = nil
    end

    while work_item = @work_items.peek do

      debug_start_of_iteration(work_item, move)

      injector.inject(work_item)
      injector.inject(move)

      if Instruction === work_item

        @work_items.pop

        results = package_results work_item.execute

        @history << work_item

        push_onto_stack(*results) if all_work_items? results

      elsif MoveArbitrator === work_item

        if work_item.complete?
          @work_items.pop

          @history << work_item

        elsif move && acceptable_anytime?(move, work_item)

          results = package_results move.execute

          push_onto_stack(*results) if all_work_items? results

          move = nil

        elsif move && acceptable?(move, work_item)

          injector.inject(move.instruction)

          results = package_results work_item.accept(move)

          push_onto_stack(*results) if all_work_items? results

          # Move has been used for this iteration, don't leave it lying
          # around for the next one.
          move = nil

        # Not able to accept this move, so keep waiting.
        else
          if move
            move.rejected_because ||= work_item.reason_to_reject(move)
          end

          break

        end

      else
        raise "unknown item #{work_item.inspect}"

      end

      debug_end_of_iteration(work_item)

    end

    d "LEAVING STACK LOOP"
  end

  def all_work_items?(items)
    items = [*items]

    !items.empty? && items.all? { |r| WorkItem === r }
  end

  def push_onto_stack *stuff
    @work_items.push(*stuff)
  end

  # Takes a result and assures it comes back in a neatly packaged array.
  def package_results(results)
    [*results].flatten
  end

  ##
  # Execute any outstanding items on the stack and then peek.
  #
  def peek
    accept nil # Pass in a false move to push the game along
    peek!
  end

  ##
  # Peek without first trying to execute the stack.
  #
  def peek!
    @work_items.peek
  end

  private

  def d(*msg)
    puts(*msg) if DEBUG_ENGINE
  end

  def debug_start_of_iteration(work_item, move)
    if DEBUG_ENGINE
      puts
      puts "START iteration"
      puts "---------------------------"
      puts "top of stack is"

      pp work_item

      if move
        puts "move is"
        pp move
      else
        puts "no move present"
      end

      puts "---------------------------"
      puts
    end
  end

  def debug_end_of_iteration(work_item)
    if DEBUG_ENGINE
      puts "end of iteration, work_item:"
      pp work_item
      puts "END iteration"
    end
  end

end

