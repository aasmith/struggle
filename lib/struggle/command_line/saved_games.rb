require "fileutils"

module CommandLine

  # The games that have been played on this computer. Each has its own file, which is
  # locked while it's being played. Otherwise two windows could add moves to the same game.

  class SavedGames

    InUse = Class.new(StandardError)

    # A game that isn't finished. Either has the +game+ as it was left, or a +problem+ that
    # explains why it can't be continued.
    Saved = Struct.new(:path, :played_at, :game, :problem)

    IN_USE = "Open in another window"
    BROKEN = "Can't be continued, as %s"

    def initialize(folder)
      @folder = folder
    end

    # Gives the block a record of a new game. Returns the path to it.

    def start
      FileUtils.mkdir_p @folder

      path = File.join(@folder, Time.now.strftime("%Y-%m-%d-%H%M%S.jsonl"))

      # Never overwrites another game.
      File.open(path, "wx") do |file|
        lock file, File::LOCK_EX

        yield GameRecord.new(file)
      end

      path
    end

    # As above, but for a game that was started before.

    def continue(path)
      File.open(path, "r+") do |file|
        lock file, File::LOCK_EX

        yield GameRecord.continue(file)
      end

      path
    end

    # The latest one first. Leaves out any without a single move, as there's nothing to
    # continue.

    def unfinished
      paths = Dir.glob(File.join(@folder, "*.jsonl"))

      paths.sort_by { |path| File.mtime(path) }.reverse.filter_map do |path|
        saved = read(path)

        saved if saved.problem || (started?(path) && saved.game.hint)
      end
    end

    private

    # A problem can be anything, as the last move in a record might have crashed the game.

    def read(path)
      saved = Saved.new(path, File.mtime(path))

      File.open(path) do |file|
        lock file, File::LOCK_SH

        saved.game = GameRecord.replay(file)
      end

      saved
    rescue InUse
      saved.problem = IN_USE
      saved
    rescue GameRecord::Invalid => error
      saved.problem = BROKEN % (error.summary || "the file is damaged")
      saved
    rescue StandardError
      saved.problem = BROKEN % "something went wrong"
      saved
    end

    # The first line only has the seed.

    def started?(path)
      File.foreach(path).first(2).size > 1
    end

    # Doesn't wait for the other window to finish.

    def lock(file, kind)
      file.flock(kind | File::LOCK_NB) or raise InUse
    end

  end
end
