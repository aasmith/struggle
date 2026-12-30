class Engine

  attr_accessor :injector

  attr_reader :permission_modifiers

  def initialize
    @work_items = Stack.new

    @history = []

    @permission_modifiers = []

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

  ## Modifiers

  def add_permission_modifier(mod)
    @permission_modifiers << mod
  end

  def remove_permission_modifier(mod)
    @permission_modifiers.delete mod
  end

  def permitted?(item)
    @permission_modifiers.all? do |mod|
      injector.inject mod
      mod.allows? item
    end
  end

  # Is the move allowed, and is it what the arbitrator is waiting for?

  def acceptable?(move, arbitrator)
    reject_mistakes { permitted?(move) && arbitrator.accepts?(move) }
  end

  # Is this something that the player can do before making the move that the
  # arbitrator is waiting for? See AnytimeMove.

  def acceptable_anytime?(move, arbitrator)
    return false unless AnytimeMove === move.instruction

    injector.inject(move.instruction)

    reject_mistakes do
      arbitrator.correct_player?(move) &&
        permitted?(move) &&
        move.instruction.allowed?
    end
  end

  # A country or card that doesn't exist is a mistake by the player, so the move
  # should be rejected like any other. The arbitrator has already been taken off
  # the stack, so would be lost if this raised an error.

  def reject_mistakes
    yield

  rescue Countries::CountryNotFoundError => error
    log error.message
    false

  rescue Cards::CardNotFoundError
    # Doesn't say which card, as it could give away the player's headline.
    log "No card found with that reference"
    false
  end

  def accept(move)
    d "ENTERING STACK LOOP"

    while work_item = @work_items.pop do

      debug_start_of_iteration(work_item, move)

      injector.inject(work_item)
      injector.inject(move)

      if Instruction === work_item

        if permitted?(work_item)

          results = package_results work_item.execute

          @history << work_item

          push_onto_stack(*results) if all_work_items? results

        end

      elsif MoveArbitrator === work_item

        if work_item.complete?
          @history << work_item

        elsif move && acceptable_anytime?(move, work_item)

          # The arbitrator is still waiting, so goes back underneath whatever
          # this leads to.
          push_onto_stack work_item

          results = package_results move.execute

          push_onto_stack(*results) if all_work_items? results

          move = nil

        elsif move && acceptable?(move, work_item)

          injector.inject(move.instruction)

          push_onto_stack work_item

          results = package_results work_item.accept(move)

          push_onto_stack(*results) if all_work_items? results

          # Move has been used for this iteration, don't leave it lying
          # around for the next one.
          move = nil

        # Not able to accept this move, put the item back and stop the loop.
        else
          if move
            log "The move by %s was rejected" % [move.player]
            log move
          end

          push_onto_stack work_item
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

