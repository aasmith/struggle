class MoveArbitrator < WorkItem
  def accepts?(move)
    raise NotImplementedError
  end

  def accept(move)
    before_execute(move)
    results = [*move.execute]
    after_execute(move)

    results
  end

  # Override in subclasses.
  def after_execute(move)
    complete
  end

  # Override in subclasses.
  def before_execute(move)
  end

  def correct_player?(move)
    # XXX
    #
    # UGH - this surfaces the whole 'do we need a player attr on Move and
    # sometimes on the Instruction as well' problem. At least ringfence it
    # into here for now.
    #
    # XXX
    instruction_player =
      move.instruction &&
      move.instruction.respond_to?(:player) &&
      move.instruction.player

    instruction_player ?
      player == instruction_player && player == move.player :
      player == move.player
  end

  def incorrect_player?(move)
    !correct_player?(move)
  end

  # Is the amount in the player's move something that can be counted out? Check this
  # before anything else about the amount, as comparing it could raise an error, and
  # 1.0 is equal to 1.
  def whole_amount?(move)
    Integer === move.instruction.amount && move.instruction.amount > 0
  end

  # Is the player passing, or stopping early? It's up to each arbitrator to decide
  # if they can.
  def noop?(move)
    Instructions::Noop === move.instruction
  end

end

