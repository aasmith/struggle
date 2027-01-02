require "helper"
require "typist"
require "struggle/command_line"

# Plays whole games from the command line, by typing random answers. Checks that every
# screen fits in the window, and never shows a hand to the wrong player.
#
# Random answers usually end in a nuclear war, long before there are ten turns.

class TypedGamesTest < Struggle::Test

  # Terminal.app on a 14" MacBook Pro, in full screen with different sizes of font.
  WINDOWS = [[136, 36], [148, 39], [161, 43], [178, 51], [222, 63]]

  # Each game has its own class, so that they can all be played at the same time.
  WINDOWS.each.with_index(1) do |(width, height), seed|
    game = Class.new(self) do
      define_method(:test_every_screen) { play_by_typing seed, width, height }
    end

    const_set "Window#{width}x#{height}", game
  end

  def play_by_typing(seed, width, height)
    session = nil

    typist = Typist.new(seed) do |screen|
      lines = screen.split("\n")

      assert_operator lines.size,            :<=, height, screen
      assert_operator lines.map(&:size).max, :<=, width,  screen

      assert_hands_are_secret session, screen
    end

    file = StringIO.new

    session = CommandLine::Session.new(
      GameRecord.new(file, seed: seed), input: typist, output: typist.output,
      window: -> { CommandLine::Window.new(width, height) }
    )

    typist.session = session
    session.play

    assert_nil session.game.hint, "Should be finished"

    # Everything that was typed is in the record, in the right order.
    assert_equal session.game.game_log.lines,
      GameRecord.replay(StringIO.new(file.string)).game_log.lines
  end

  # Nobody's hand is shown while the keyboard is being passed, and after that it's only the
  # one for whoever is deciding. There's a frame in front of it.
  def assert_hands_are_secret(session, screen)
    game  = session.game
    shown = screen.scan(/^ *(US|USSR) HAND/).flatten

    # These don't have a frame, as both of them can look.
    public_screen = /\A(Press return|Type y to take|If you both agree)/

    return assert_empty(shown) if screen.lines.last.match?(public_screen)

    # Something should always say why a card can't be used.
    refute_includes screen, "not one of the choices"

    player   = game.hint.player
    revealed = game.events_this_turn.modifiers(player.opponent, RevealedHand).any?
    allowed  = [player, *(player.opponent if revealed)].map(&:to_s)

    if Typist.waiting?(screen)
      # Could be one of the cards, or the second half of a long hand.
      assert_empty shown - allowed
    elsif session.question.about && shown.empty?
      # The text of a card can take its place, if there isn't room for both.
      assert_includes screen, session.question.about.description.split.first(3).join(" ")
    else
      assert_equal allowed, shown
    end
  end

end
