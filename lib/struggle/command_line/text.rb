module CommandLine

  # Fits text into the width of the screen. None of these count the codes for colours.

  module Text

    # Puts items next to each other, on as many lines as it takes. An item is never split.

    def self.flow(items, width, gap: "  ")
      items.each_with_object([]) do |item, lines|
        if lines.any? && size(lines.last) + gap.size + size(item) <= width
          lines.last << gap << item
        else
          lines << +item
        end
      end
    end

    # Breaks a line between words. Everything after the first line is indented, so that it's
    # clear that they belong together.

    def self.wrap(line, width, indent: 2)
      line.split(/(?<=\S) /).each_with_object([]) do |word, lines|
        if lines.any? && size(lines.last) + 1 + size(word) <= width
          lines.last << " " << word
        else
          lines << (lines.empty? ? +word : " " * indent + word.lstrip)
        end
      end
    end

    # Puts a heading in front of the first line, and lines up the rest.

    def self.with_title(title, lines, width)
      lines.each_with_index.map do |line, i|
        (i.zero? ? pad(title, width) : " " * width) + line
      end
    end

    def self.pad(text, width)
      text + " " * [width - size(text), 0].max
    end

    def self.size(text)
      text.gsub(Style::ESCAPE, "").size
    end

  end
end
