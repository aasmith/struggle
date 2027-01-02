class WorkItem
  extend Injectable

  needs :game_log

  def initialize(**args)
    @complete = false
  end

  def complete?() @complete end
  def incomplete?() !complete?() end

  private

  def complete
    @complete = true
  end

  # Tells both players what has happened, by adding it to the log of the game. Each
  # argument is a line.
  #
  # Returns nil, as this is often the last thing that an instruction does. Otherwise the
  # lines would look like its result.

  def log(*lines)
    game_log.write(*lines)

    nil
  end

  # The same, but for something that was a secret until now, or that was left to chance. A
  # player might want to take back their move once they know it.

  def reveal(*lines)
    game_log.reveal(*lines)

    nil
  end

  # Use this after a line that is about a card, once both players have seen it. See
  # GameLog#show.

  def show(card)
    game_log.show(card)

    nil
  end
end

