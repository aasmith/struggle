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
end

