module CommandLine

  # What happens before and after a game. Offers any that aren't finished, and then says
  # where the record is.

  class Launcher

    NEW = "n"

    LONGEST_TIME = "TURN 10, USSR ROUND 7 OF 8".size

    # The +options+ are for the Session.

    def initialize(saved_games, input: $stdin, output: $stdout,
                   style: Style.new(enabled: true), **options)
      @saved_games = saved_games
      @input       = input
      @output      = output
      @style       = style
      @options     = options
    end

    def run
      broken, playable = @saved_games.unfinished.partition(&:problem)

      # There's nothing to ask about if they are all finished.
      if broken.empty? && playable.empty?
        path = @saved_games.start { |record| play(record) }
      else
        show_list(playable, broken)

        path = choose(playable)
      end

      say_goodbye(path) if path
    rescue SavedGames::InUse
      @output.puts "That game is open in another window."
    rescue Interrupt
      # Nothing has been started yet, as a Session deals with its own.
    end

    private

    def show_list(playable, broken)
      @output.puts "These games aren't finished:", ""

      playable.each.with_index(1) do |saved, number|
        status = Status.new(saved.game, style: @style)

        @output.puts "  %s  %s  %s  %s" % [
          @style.apply(:bold, "%2s" % number), played_at(saved),
          Text.pad(status.time, LONGEST_TIME), status.leader
        ]
      end

      broken.each do |saved|
        @output.puts "      %s  %s (%s)" % [
          played_at(saved), saved.problem, File.basename(saved.path)
        ]
      end

      @output.puts
    end

    def played_at(saved)
      Text.pad(saved.played_at.strftime("%B %-d at %H:%M"), 21)
    end

    # Plays the one that was chosen. Returns the path to it, or nil if the player has
    # changed their mind.

    def choose(playable)
      numbers = playable.each.with_index(1).to_h { |saved, number| [number.to_s, saved] }

      default, hint =
        if playable.empty?
          [NEW, "Press return for a new game"]
        else
          ["1", "Press return to continue 1, or type another number, or n for a new game"]
        end

      loop do
        @output.print hint, " > "

        text = @input.gets&.strip&.downcase

        return if text.nil? || text == "quit"

        text = default if text.empty?

        return @saved_games.start { |record| play(record) } if text == NEW

        saved = numbers[text] or next

        return @saved_games.continue(saved.path) { |record| play(record) }
      end
    end

    def play(record)
      Session.new(
        record, input: @input, output: @output, style: @style, **@options
      ).play

      @finished = record.game.hint.nil?
    end

    def say_goodbye(path)
      @output.puts "The record of this game is in #{path}"
      @output.puts "Start again to continue it." unless @finished
    end

  end
end
