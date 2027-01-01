class Instruction < WorkItem
  def execute
    result = action
    complete
    result
  end

  def action
    raise NotImplementedError
  end

  # Says what this does in plain words, such as "Attempt a coup in Iran". Only needed by
  # the ones that a player can choose, and has to work before it's executed.
  #
  # Leaves out which player it is. See MoveArbitrator#describe.
  def describe
    raise NotImplementedError
  end

  def inspect
    args = self.class.arguments.map do |a|
      "%s: %s" % [a, send(a).inspect]
    end

    "%s(%s)" % [self.class.name.sub(/^Instructions/, "I"), args.join(", ")]
  end
end
