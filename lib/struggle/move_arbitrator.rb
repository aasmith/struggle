class MoveArbitrator < WorkItem
  # Would this accept the move? Only checks, so nothing should change by asking.
  def accepts?(move)
    raise NotImplementedError
  end

  # Would this accept all of these moves, one after the other? Checks that before any of
  # them are made, so that a player can't get halfway. Each move has to be for a different
  # country, as they can't be checked separately if one of them changes another.
  def accepts_all?(moves)
    moves.all? { |move| accepts?(move) } && enough_left_for?(moves)
  end

  # Most only need a single move. Override this for those that need more, to add up what
  # the moves would use.
  def enough_left_for?(moves)
    moves.one?
  end

  # Lists what the player could do, as instructions. Anything that is accepted has to be
  # listed, but not everything on the list has to be accepted. For example, it can have a
  # coup in a country that DEFCON protects. Leave the rules to +accepts?+.
  #
  # Influence is listed one point at a time, even if the player can move more than that
  # at once.
  def possible_instructions
    raise NotImplementedError
  end

  # What the player has to decide right now, such as "Add influence (3 left)".
  def question
    raise NotImplementedError
  end

  # Describes one of the player's moves in plain words, such as "Attempt a coup in Iran".
  # Override this if the instruction doesn't know enough to do it by itself.
  def describe(move)
    noop?(move) ? describe_passing : move.instruction.describe
  end

  # Describes what it means to play a Noop instruction, which is different each time. For
  # example, it can be to stop early, or to turn something down.
  def describe_passing
    "Pass"
  end

  # Explains why a move isn't accepted, for the player who made it. There's nothing to
  # say by default. Override this if they might not know, such as when an event is
  # prevented by another one.
  def reason_to_reject(move)
  end

  # Says in a few words why the player can't choose one of the cards that they have, such
  # as "not a headline". Only asked about a card that they can't choose. Override this if
  # the player chooses a card, as the default doesn't tell them much.
  def reason_to_leave_out(card)
    "not one of the choices"
  end

  # Should the log say what the player decided? Most instructions say what they do when
  # they are executed, so by default this is only for passing.
  def log_decision?(move)
    noop?(move)
  end

  def accept(move)
    log "%4s: %s" % [player, describe(move)] if log_decision?(move)

    before_execute(move)
    results = [*move.execute]
    after_execute(move)

    results
  end

  # Called after a move has been executed. Completes the arbitrator, as most of them
  # only need a single move. Override this for those that need more, such as
  # Arbitrators::Realignment.
  def after_execute(move)
    complete
  end

  # Called before a move is executed. Does nothing, so override this if the
  # instruction needs something from the arbitrator, such as Arbitrators::Coup.
  def before_execute(move)
  end

  # Returns true if the move is by the player that this arbitrator is waiting for, and
  # its instruction is for that player as well. See Move for the difference.
  #
  # Some instructions don't have a player, such as Noop. Then only the move matters.
  def correct_player?(move)
    instruction = move.instruction

    move.player == player &&
      (!instruction.respond_to?(:player) || instruction.player == player)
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

