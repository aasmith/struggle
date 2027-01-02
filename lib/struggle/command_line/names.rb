module CommandLine

  # Finds a name from the start of it, ignoring capitals and punctuation. So "west g" is
  # West Germany, and "laos" is Laos/Cambodia.

  class Names

    # Use +kind+ for what they are the names of, such as "countries".

    def initialize(names, kind)
      @names = names
      @kind  = kind
    end

    def find(text)
      found = matches(text)

      return found.first if found.one?

      raise Question::Unclear, "There is no #{text.inspect}" if found.empty?

      raise Question::Unclear, "#{text.inspect} could be #{list(found)}"
    end

    # A whole name always wins, as it might also be the start of another one. Otherwise, it
    # can be the start of any word if it isn't the start of the name.

    def matches(text)
      text = simplify(text)

      return [] if text.empty?

      [
        ->(name) { name == text },
        ->(name) { name.start_with?(text) },
        ->(name) { name.include?(" #{text}") }
      ].each do |rule|
        found = @names.select { |name| rule.call(simplify(name)) }

        return found if found.any?
      end

      []
    end

    def simplify(text)
      text.downcase.gsub(/[^a-z0-9]+/, " ").strip
    end

    def list(names)
      return "#{names.size} #{@kind}" if names.size > 5

      *first, last = names

      "#{first.join(", ")} or #{last}"
    end

  end
end
