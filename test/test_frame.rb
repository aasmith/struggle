require "helper"
require "struggle/command_line"

# The frame around a page that only one player should see. See SessionTest for which ones
# have a frame, and TypedGamesTest for whether everything still fits.

class FrameTest < Struggle::Test

  PAGE = "The map\nUS: Play a card\n> "

  def test_frame
    frame = frame(US, 138, 40)

    assert_equal CommandLine::Window.new(134, 38), frame.inside

    bar = "\e[1;97;44m \e[0m"

    top, *page, bottom = frame.around(PAGE).split("\n")

    assert_equal "\e[1;97;44m#{"  US EYES ONLY".ljust(138)}\e[0m", top

    assert_equal [
      "#{bar} #{"The map".ljust(134)} #{bar}",
      "#{bar} #{"US: Play a card".ljust(134)} #{bar}",
      "#{bar} #{"> ".ljust(134)} #{bar}"
    ], page

    # Goes up to the line before, and then to just after the prompt.
    assert_equal "\e[1;97;44m#{" " * 138}\e[0m\e[A\e[5G", bottom
  end

  def test_is_in_the_colour_of_the_player
    text = frame(USSR, 138, 40).around(PAGE)

    assert_includes text, "\e[1;97;41m  USSR EYES ONLY "
    refute_includes text, "97;44"
  end

  # There are no lines to spare.
  def test_short_window_only_has_the_sides
    frame = frame(US, 138, 39)

    assert_equal CommandLine::Window.new(134, 39), frame.inside

    lines = frame.around("The map\nUS: Play a card > ").split("\n")

    assert_equal 2, lines.size
    assert lines.all? { |line| line.start_with?("\e[1;97;44m \e[0m ") }
    assert lines.last.end_with?(" \e[1;97;44m \e[0m\e[21G")
  end

  # The map is 130 wide.
  def test_narrow_window_has_no_frame
    frame = frame(US, 133, 40)

    assert_equal CommandLine::Window.new(133, 40), frame.inside
    assert_equal PAGE, frame.around(PAGE)

    refute_equal PAGE, frame(US, 134, 40).around(PAGE)
  end

  # A bar would otherwise end the colour too early.
  def test_colours_carry_on_after_wrapping
    text = CommandLine::Text

    assert_equal ["\e[1m\e[94mone\e[0m", "\e[1m\e[94m  two\e[0m\e[0m", "  three"],
      text.wrap("\e[1m\e[94mone two\e[0m\e[0m three", 6)

    assert_equal ["\e[1mone\e[0m two", "  three"],
      text.wrap("\e[1mone\e[0m two three", 7)
  end

  def frame(player, width, height)
    CommandLine::Frame.new(
      player, window: CommandLine::Window.new(width, height),
      style: CommandLine::Style.new(enabled: true)
    )
  end

end
