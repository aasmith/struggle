module CommandLine

  # Adds emphasis to text, using codes that the terminal understands. These are only the
  # basic ones, which every terminal has, and which follow the colours of its theme.
  #
  # Colour is never the only way to tell something, as it can be turned off.

  class Style

    CODES = {
      bold:      1,
      faint:     2,
      underline: 4,
      heading:   7,          # Swaps the colours of the text and the background
      us:        94,         # Blue
      ussr:      91,         # Red
      good:      92,         # Green
      warning:   93,         # Yellow
      danger:    91,
      us_control:   "97;44", # White, on blue
      ussr_control: "97;41"  # White, on red
    }

    # Includes the codes that only move the cursor, see Frame.
    ESCAPE = /\e\[[\d;]*[mAG]/

    RESET = "\e[0m"

    # Use +enabled+ for a terminal. Otherwise the codes would end up in the text.

    def initialize(enabled:)
      @enabled = enabled
    end

    def apply(*names, text)
      return text.to_s if names.empty? || !@enabled

      "\e[#{CODES.fetch_values(*names).join(";")}m#{text}#{RESET}"
    end

    # In the colour of the player.

    def player(player, text)
      apply player.us? ? :us : :ussr, text
    end

    # On the colour of the player, which stands out the most.

    def control(player, text, bold: true)
      name = player.us? ? :us_control : :ussr_control

      bold ? apply(:bold, name, text) : apply(name, text)
    end

  end
end
