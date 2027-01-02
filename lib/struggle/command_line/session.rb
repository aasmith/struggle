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

    # What a player can type instead of answering a question, for "?" to list.
    COMMANDS = {
      "hand"      => "your hand, with what is written on each card",
      "card nato" => "any card, by the start of its name",
      "card 3"    => "the third card in your hand",
      "log"       => "everything that has happened",
      "effects"   => "everything in effect, and what it does",
      "map"       => "the map by itself",
      "undo"      => "take back the latest move",
      "quit"      => "stop playing, and continue another time"
    }

    attr_reader :record, :question

    # The +window+ is asked for its size before every screen, as it can change.

    def initialize(record, input: $stdin, output: $stdout, window: Window.method(:current),
                   style: Style.new(enabled: true))
      @record = record
      @input  = input
      @output = output
      @window = window
      @style  = style

      @takebacks = Takebacks.new(record)

      # How much of the log each player has had the chance to read.
      @read = { US => 0, USSR => 0 }
    end

    def game
      record.game
    end

    def play
      @output.print ENTER

      # Carries on if the move that ended the game was taken back.
      loop do
        ask while game.hint

        break if show_ending
      end
    rescue Quit, Interrupt
      # Nothing to do. Every move so far is in the record.
    ensure
      @output.print LEAVE
    end

    private

    # Asks until there's an answer, and then makes the moves. One answer can be for more
    # than one move, and the game might need something from the other player in between.
    #
    # If a move is taken back then the game is waiting for something else, so it stops.

    def ask
      return unless @player == game.hint.player || hand_over

      @question = Question.for(game)
      message   = nil

      until Array === @question
        show_page message

        begin
          message   = nil
          @question = answer(@question) or return
        rescue Question::Unclear => error
          message = error.message
        end
      end

      @question.each { |move| @takebacks.make(move) }
    end

    # Has the player's hand, so there's a frame around it. That goes for everything that the
    # other player shouldn't see.

    def show_page(message)
      @takebacks.shown_to @player

      frame = Frame.new(@player, window: @window.call, style: @style)

      page = Page.new(
        game, @question, message: message, window: frame.inside, style: @style
      )

      show frame.around(page)
    end

    # What the player typed leads to some moves, or another question. Nil if they took back a
    # move instead.

    def answer(question)
      text = read

      case text.strip.downcase
      when "undo"    then return if undo
      when "log"     then show_log
      when "map"     then show_map
      when "effects" then show_effects
      when "?"       then show_commands
      when "hand"    then show_hand
      when /\Acard\b(.*)/ then show_card(question.find_card($1.strip))
      else return question.answer(text)
      end

      question
    end

    # What is written on each of the player's cards, along with what is in effect, as that
    # matters when they are thinking about how to use them.

    def show_hand
      hands   = Hand.shown_to(@player, game, style: @style).flat_map(&:with_descriptions)
      in_play = InPlay.new(game, width: nil, style: @style).long_lines

      in_play = ["", *in_play] if in_play.any?

      show_in_pages "What you are holding", [*hands, *in_play], secret: true
    end

    # Any card in the game. It's a secret, as the other player might wonder why they asked.

    def show_card(card)
      hand = Hand.new(game, @player, style: Style.new(enabled: false))

      show_in_pages hand.label(card), hand.about(card), secret: true
    end

    def show_map
      show [Screen.new(game, style: @style, tight: true), "Press return to go back > "].
        join("\n")

      read
    end

    def show_commands
      width = COMMANDS.keys.map(&:size).max + 3

      lines = COMMANDS.map do |command, meaning|
        Text.pad(@style.apply(:bold, command), width) + meaning
      end

      show_in_pages "What you can type instead of an answer", lines
    end

    # What each event in effect does.

    def show_effects
      show_in_pages "What is in effect", Effects.new(game, style: @style).lines
    end

    # Starts from the top, and waits before each page. Use +secret+ if it's only for the
    # player who is deciding.

    def show_in_pages(title, lines, secret: false)
      until lines.empty?
        frame  = Frame.new(@player, window: @window.call, style: @style)
        window = secret ? frame.inside : @window.call

        count = Notice.count_first(lines, window: window, style: @style)
        shown = lines.shift(count)

        notice = Notice.new(
          title, shown, window: window, style: @style,
          prompt: lines.empty? ? "Press return to go back" :
                                 "Press return for more, or b to go back"
        )

        show secret ? frame.around(notice) : notice

        break if read.strip.downcase == Question::BACK
      end
    end

    # Takes back the latest move, once the player has seen which one it is. Returns true if
    # they did.
    #
    # Only says what is in the log, as the move might be for a headline. Both players could
    # be looking at the screen.

    def undo
      raise Question::Unclear, "There is nothing to take back" if record.moves.empty?

      reason = @takebacks.reason

      reason ? undo_if_both_agree(reason) : undo_alone
    end

    def undo_alone
      confirm_undo(
        "y", "Take back the latest move?",
        prompt: "Type y to take it back, or press return to keep it"
      )
    end

    # It takes more than a "y", so that nobody does this by themselves out of habit. Both of
    # them are looking at the screen, so the next hand has to wait until they are ready.

    def undo_if_both_agree(reason)
      undone = confirm_undo(
        "agree", "You would both have to agree to take this back, as #{reason}",
        prompt: %(If you both agree, type "agree" to take it back, or press return to keep it)
      )

      @player = nil if undone

      undone
    end

    def confirm_undo(answer, title, prompt:)
      show Notice.new(
        title, record.latest_lines, prompt: prompt, window: @window.call, style: @style
      )

      return false unless read.strip.downcase == answer

      @takebacks.take_back

      # It's a new game that was played up to here. If there are no moves left, then it
      # hasn't even dealt the first cards yet.
      game.hint

      # The log is shorter now, and they haven't read what comes next.
      @read.transform_values! { |size| [size, log_size].min }

      true
    end

    # Shows what happened since the player last decided something, which both of them can
    # see. Their hand comes after this. See News.
    #
    # Returns false if the other player took back their move instead, as it's often the last
    # point of influence that ends their turn.

    def hand_over
      @read[@player] = log_size if @player

      @player = game.hint.player

      news = News.new(
        game.game_log, from: @read[@player], window: @window.call, style: @style
      ).lines

      news = ["The latest move was taken back."] if news.empty?

      show_to_both(
        "It's the #{@player}'s turn to decide", news,
        prompt: "Press return when only the #{@player} can see the screen"
      )
    end

    # Waits until one of the players presses return. They can also take back the latest
    # move, which returns false. Then it's up to the next screen whose turn it is.

    def show_to_both(title, lines, prompt:)
      message = nil

      loop do
        show Notice.new(
          title, lines, prompt: prompt, message: message, window: @window.call,
          style: @style
        )

        return true unless read.strip.downcase == "undo"

        begin
          message = nil

          if undo
            @player = nil
            return false
          end
        rescue Question::Unclear => error
          message = error.message
        end
      end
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

    # Returns false if the move that ended it was taken back, such as starting a nuclear war
    # by mistake.

    def show_ending
      winner = game.victory.winner

      show_to_both(
        winner ? "The #{winner} wins" : "It's a draw", game.game_log.lines,
        prompt: "Press return to finish"
      )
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
