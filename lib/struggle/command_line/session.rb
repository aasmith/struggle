module CommandLine

  # Two people playing a game at the same keyboard, from the first question to the end.
  #
  # Whenever it's someone else's turn to decide, the last hand is cleared from the screen.
  # The next one isn't shown until they press return.

  class Session

    Quit = Class.new(StandardError)

    # A separate screen, like an editor has. Leaving it brings back whatever was in the
    # terminal before, and there's no scrolling up to see someone's hand.
    ENTER = "\e[?1049h"
    LEAVE = "\e[?1049l"
    CLEAR = "\e[H\e[2J"

    attr_reader :record, :question

    # The +window+ is asked for its size before every screen, as it can change.

    def initialize(record, input: $stdin, output: $stdout, window: Window.method(:current),
                   style: Style.new(enabled: true))
      @record = record
      @input  = input
      @output = output
      @window = window
      @style  = style

      # How much of the log each player has had the chance to read.
      @read = { US => 0, USSR => 0 }
    end

    def game
      record.game
    end

    def play
      @output.print ENTER

      ask while game.hint

      show_ending
    rescue Quit, Interrupt
      # Nothing to do. Every move so far is in the record.
    ensure
      @output.print LEAVE
    end

    private

    # Asks until there's an answer, and then makes the moves. One answer can be for more
    # than one move, and the game might need something from the other player in between.

    def ask
      hand_over unless @player == game.hint.player

      @question = Question.for(game)
      message   = nil

      until Array === @question
        show_page message

        begin
          message   = nil
          @question = answer(@question)
        rescue Question::Unclear => error
          message = error.message
        end
      end

      @question.each { |move| record.accept(move) }
    end

    # The only thing that isn't for both players to see, so it has a frame.

    def show_page(message)
      frame = Frame.new(@player, window: @window.call, style: @style)

      page = Page.new(
        game, @question, message: message, window: frame.inside, style: @style
      )

      show frame.around(page)
    end

    def answer(question)
      text = read

      case text.strip.downcase
      when "log" then show_log
      when "map" then show_map
      when "effects" then show_effects
      else return question.answer(text)
      end

      question
    end

    def show_map
      show [Screen.new(game, style: @style, tight: true), "Press return to go back > "].
        join("\n")

      read
    end

    # What each event in effect does, starting from the top.

    def show_effects
      lines = Effects.new(game, style: @style).lines

      until lines.empty?
        window = @window.call

        count = Notice.count_first(lines, window: window, style: @style)
        shown = lines.shift(count)

        show Notice.new(
          "What is in effect", shown, window: window, style: @style,
          prompt: lines.empty? ? "Press return to go back" :
                                 "Press return for more, or b to go back"
        )

        break if read.strip.downcase == Question::BACK
      end
    end

    # Shows what happened since the player last decided something, which both of them can
    # see. Their hand comes after this.

    def hand_over
      @read[@player] = log_size if @player

      @player = game.hint.player

      news = game.game_log.lines.drop(@read[@player])

      show Notice.new(
        "It's the #{@player}'s turn to decide", news,
        prompt: "Press return when only the #{@player} can see the screen",
        window: @window.call, style: @style
      )

      read
    end

    # The whole log, starting from the end.

    def show_log
      lines = game.game_log.lines

      until lines.empty?
        notice = Notice.new(
          "Everything so far", lines,
          prompt: "Press return for earlier, or b to go back",
          window: @window.call, style: @style
        )

        show notice

        break if read.strip.downcase == Question::BACK

        lines = lines.first(notice.hidden)
      end
    end

    def show_ending
      winner = game.victory.winner

      show Notice.new(
        winner ? "The #{winner} wins" : "It's a draw", game.game_log.lines,
        prompt: "Press return to finish", window: @window.call, style: @style
      )

      read
    end

    def log_size
      game.game_log.lines.size
    end

    def show(page)
      @output.print CLEAR, page
    end

    # Nil is the end of the input, which is what Ctrl-D does.

    def read
      text = @input.gets or raise Quit

      raise Quit if text.strip.downcase == "quit"

      text
    end

  end
end
