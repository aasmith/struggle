module CommandLine

  # Asks a player to choose between some moves, and works out what they typed.
  #
  # An answer is either a list of moves to make, or another question. For example, choosing
  # a card leads to what it should be used for. If it can't be understood, then it raises
  # Unclear, with something to tell the player.

  class Question

    Unclear = Class.new(StandardError)

    PASS = "pass"
    BACK = "b"

    # Chooses the right kind of question for whatever the game is waiting for.

    def self.for(game)
      moves = game.legal_moves

      # These can come with any of the others.
      extra, main = moves.partition do |move|
        Instructions::Noop === move.instruction || AnytimeMove === move.instruction
      end

      kind_for(main).new(game, main, extra: extra)
    end

    def self.kind_for(moves)
      instructions = moves.map(&:instruction)

      if instructions.empty?
        ListQuestion
      elsif instructions.all? { |i| i.respond_to?(:card_ref) }
        CardQuestion
      elsif instructions.all? { |i| i.respond_to?(:country_name) }
        instructions.map(&:class).uniq.one? ? CountryQuestion : ActionQuestion
      elsif instructions.all? { |i| Instructions::RelocateInfluence === i }
        RelocationQuestion
      else
        ListQuestion
      end
    end

    attr_reader :game, :moves, :title

    # The +extra+ moves are for passing, and anything that an event allows at any time. Use
    # +follows+ if this came from another question, so that the player can go back to it.

    def initialize(game, moves, extra: [], follows: false, title: game.hint.question)
      @game    = game
      @moves   = moves
      @extra   = extra
      @follows = follows
      @title   = title
    end

    # What can be typed, with what it means. Leaves out anything that's easier to explain
    # in the +help+.

    def choices
      extra_choices
    end

    # How to answer, if the choices don't make that clear.

    def help
    end

    # The names of any countries that could be an answer, to point them out on the map.

    def countries
      []
    end

    # The card that the question is about, so that the player can read it.

    def about
    end

    # The cards that could be an answer, to point them out in the hand.

    def card_refs
      []
    end

    # Any card in the game, by the start of its name. Or one that's on the screen, by its
    # number.

    def find_card(text)
      unclear 'Type a name or a number after it, such as "card nato"' if text.empty?

      if text.match?(/\A\d+\z/)
        ref = numbers.key(text) or unclear "There is no card #{text}"

        game.cards.find_by_ref(ref)
      else
        name = Names.new(game.cards.map(&:name), "cards").find(text)

        game.cards.find { |card| card.name == name }
      end
    end

    # The numbers of the cards that are on the screen, by their ref.

    def numbers
      in_hand
    end

    def answer(text)
      text = text.strip.downcase.squeeze(" ")

      return Question.for(game) if @follows && [BACK, ""].include?(text)

      # There's nothing to decide if there is only one thing to do.
      return answer_for_only(*moves, *@extra) if text.empty? && [*moves, *@extra].one?

      unclear "Type one of the choices" if text.empty?

      chosen = extra_moves[text]

      chosen ? [chosen] : answer_for(text)
    end

    private

    def answer_for_only(move)
      [move]
    end

    # These are words, or have a letter, so that they don't get mixed up with a number.

    def extra_moves
      anytime, passing = @extra.partition { |move| AnytimeMove === move.instruction }

      {
        **passing.to_h { |move| [PASS, move] },
        **anytime.each.with_index(1).to_h { |move, number| ["x#{number}", move] }
      }
    end

    def extra_choices
      choices = extra_moves.transform_values { |move| game.describe(move) }

      @follows ? { **choices, BACK => "go back" } : choices
    end

    def in_hand
      @in_hand ||= Hand.shown_to(game.hint.player, game).map(&:numbers).reduce(:merge)
    end

    # Numbers for a list of choices.

    def numbered(items)
      items.each.with_index(1).to_h { |item, number| [number.to_s, item] }
    end

    def find_choice(choices, text)
      choices.fetch(text) { unclear "#{text.inspect} isn't one of the choices" }
    end

    def unclear(message)
      raise Unclear, message
    end

    # Shows the player what they typed, as it's easy to get the wrong country. Use +help+ for
    # anything else that they should know first.

    def confirm(moves, title: game.describe(moves.first), help: nil)
      ConfirmQuestion.new(game, moves, title: "#{title}?", help: help)
    end

  end

  # A numbered list, for when there aren't many.

  class ListQuestion < Question

    def choices
      { **numbered(moves).transform_values { |move| game.describe(move) }, **super }
    end

    private

    def answer_for(text)
      [find_choice(numbered(moves), text)]
    end

  end

  # A card, by its number. The next question shows what is written on it, and asks what to
  # do with it. Both can be answered at once, such as "3i" to use the third card for
  # influence.

  class CardQuestion < Question

    # Cards in a hand are already on the screen. The others, such as from the discards, are
    # listed here.

    def choices
      others = by_card.keys - in_hand.keys

      { **others.to_h { |ref| [numbers.fetch(ref), name(ref)] }, **super }
    end

    def help
      "Type the number of a card"
    end

    def card_refs
      by_card.keys & in_hand.keys
    end

    # Carries on counting after the last card in a hand, so that every number is different.

    def numbers
      others = (by_card.keys - in_hand.keys).each.with_index(in_hand.size + 1)

      { **in_hand, **others.to_h { |ref, number| [ref, number.to_s] } }
    end

    private

    def answer_for(text)
      number, letter = text.match(/\A(\d+) ?([a-z]?)\z/)&.captures

      unclear help unless number

      ref = numbers.key(number) or unclear "There is no card #{number}"

      chosen = by_card[ref] or return read_only(ref, letter)

      question = question_about(chosen, name(ref))

      letter.empty? ? question : question.answer(letter)
    end

    # Nothing can be done with the card, but the player can still read it, and find out why.
    # The hand doesn't say, as there would be too much to read.

    def read_only(ref, letter)
      card  = game.cards.find_by_ref(ref)
      title = "#{card.name} can't be used right now (#{reason_to_leave_out(card)})"

      unclear title unless letter.empty?

      UnusableCardQuestion.new(game, card, title: title)
    end

    # An event might have revealed the other player's hand, so those have numbers as well.

    def reason_to_leave_out(card)
      player = game.hint.player

      return "in the #{player.opponent} hand" if game.hand(player.opponent).include?(card)

      game.hint.reason_to_leave_out(card)
    end

    # Always shows the card before anything happens to it, even if there's only one thing to
    # do with it. Otherwise a player could play a card when they only wanted to read it.

    def question_about(moves, name)
      if moves.any? { |move| Instructions::PlayCard === move.instruction }
        PurposeQuestion.new(game, moves, follows: true, title: "Use #{name} for what?")
      else
        confirm moves
      end
    end

    def answer_for_only(move)
      answer_for numbers.fetch(move.instruction.card_ref)
    end

    def by_card
      @by_card ||= moves.group_by { |move| move.instruction.card_ref }
    end

    def name(ref)
      game.cards.find_by_ref(ref).name
    end

  end

  # Shows what is written on a card that can't be chosen. There's nothing to decide, so the
  # player can only go back.

  class UnusableCardQuestion < Question

    attr_reader :about

    def initialize(game, card, title:)
      super(game, [], follows: true, title: title)

      @about = card
    end

    private

    def answer_for(text)
      unclear "Type b to go back"
    end

  end

  # What a card should be used for, by letter.

  class PurposeQuestion < Question

    LETTERS = {
      INFLUENCE => "i", COUP => "c", REALIGNMENT => "r", SPACE => "s", EVENT => "e"
    }

    # Some events let a player discard a card instead.
    DISCARD = "d"

    def choices
      purposes = by_letter.transform_values do |move|
        purpose = PURPOSES.fetch(action(move), "nothing, and discard it")

        action(move) == SPACE ? "#{purpose} (roll #{space_race_roll})" : purpose
      end

      { **purposes, **super }
    end

    def about
      game.cards.find_by_ref(moves.first.instruction.card_ref)
    end

    # What the card is worth, and anything else that might change the player's mind.

    def help
      [value, opponent_event, why_no_event].compact.join(". ")
    end

    private

    def answer_for(text)
      move = find_choice(by_letter, text)

      return [move] unless action(move) == SPACE

      confirm [move], help: "Roll #{space_race_roll} to reach #{next_space}"
    end

    # What the player needs to roll to advance, such as "1 to 3".

    def space_race_roll
      range = game.space_race.entry_requirement(game.hint.player).roll_range

      "#{range.begin} to #{range.end}"
    end

    def next_space
      game.space_race.label(game.space_race.position(game.hint.player) + 1)
    end

    # Always in the same order, so that a player gets used to it.

    def by_letter
      @by_letter ||= begin
        letters = moves.to_h { |move| [LETTERS.fetch(action(move), DISCARD), move] }

        letters.sort_by { |letter, _| [*LETTERS.values, DISCARD].index(letter) }.to_h
      end
    end

    # Nil if the card isn't being played.

    def action(move)
      move.instruction.card_action if Instructions::PlayCard === move.instruction
    end

    # Operations are worth the same, whichever kind they are.

    def value
      move = moves.find { |m| [INFLUENCE, COUP, REALIGNMENT].include?(action(m)) }

      return unless move

      game.injector.inject(move.instruction)
      move.instruction.ops_counter.describe(game.countries)
    end

    # Whatever the arbitrator has to add to the description of a move.

    def opponent_event
      moves.each do |move|
        extra = game.describe(move).delete_prefix(move.instruction.describe)

        return extra.delete_prefix(". ").delete_suffix(".") unless extra.empty?
      end

      nil
    end

    # Nil if the event is possible, or if the card doesn't have one.

    def why_no_event
      card_ref = moves.first.instruction.card_ref

      move = game.possible_moves.find do |possible|
        action(possible) == EVENT && possible.instruction.card_ref == card_ref
      end

      game.hint.reason_to_reject(move) if move
    end

  end

  # Which kind of action to take, when an event allows more than one in some countries.

  class ActionQuestion < Question

    NAMES = {
      Instructions::AddInfluence    => "Add influence",
      Instructions::RemoveInfluence => "Remove influence",
      Instructions::Coup            => "Attempt a coup",
      Instructions::Realignment     => "Roll for realignment"
    }

    def choices
      { **numbered(by_kind.keys).transform_values { |kind| NAMES.fetch(kind) }, **super }
    end

    private

    def answer_for(text)
      kind = find_choice(numbered(by_kind.keys), text)

      CountryQuestion.new(
        game, by_kind.fetch(kind), follows: true, title: NAMES.fetch(kind)
      )
    end

    def by_kind
      @by_kind ||= moves.group_by { |move| move.instruction.class }
    end

  end

  # Typing the start of a country's name is enough, as long as it's the only one. Influence
  # can be for several countries at once, such as "italy 2, poland".

  class CountryQuestion < Question

    def help
      influence? ? 'Type countries, such as "italy 2, poland"' : "Type a country"
    end

    def countries
      moves.map { |move| move.instruction.country_name }
    end

    private

    def answer_for(text)
      parts = text.split(",").map(&:strip).reject(&:empty?)

      unclear help if parts.empty?
      unclear "One country at a time" if parts.size > 1 && !influence?

      chosen = parts.map { |part| move_for(part) }

      twice = chosen.map { |move| move.instruction.country_name }.tally.key(2)

      unclear "#{twice} is there twice" if twice
      unclear "That's more than you have left" unless game.hint.accepts_all?(chosen)

      confirm chosen, title: summary(chosen)
    end

    def move_for(part)
      text, amount = part.match(/\A(.*?)(?: ?(\d+))?\z/).captures

      name = Names.new(game.countries.map(&:name), "countries").find(text)
      move = moves.find { |possible| possible.instruction.country_name == name }

      unclear "#{name} isn't possible right now" unless move

      amount ? with_amount(move, amount.to_i) : move
    end

    # Most of the listed moves are for a single point. The others have to be for all of the
    # influence in the country.

    def with_amount(move, amount)
      name = move.instruction.country_name

      unclear "Leave out the number for #{name}" unless influence?

      changed = Move.new(
        player:      move.player,
        instruction: move.instruction.class.new(
          influence: move.instruction.influence, amount: amount, country_name: name
        )
      )

      return changed if game.engine.accepts?(changed)

      unclear "It can't be #{amount} for #{name}"
    end

    # The whole description for the first one, and then only what's different.

    def summary(moves)
      first, *rest = moves

      direction = Instructions::RemoveInfluence === first.instruction ? "from" : "to"

      others = rest.map do |move|
        "#{move.instruction.amount} #{direction} #{move.instruction.country_name}"
      end

      [game.describe(first), *others].join(", ")
    end

    def influence?
      moves.first.instruction.respond_to?(:amount)
    end

  end

  # From one country to another, such as "poland to cuba 2".

  class RelocationQuestion < Question

    def help
      'Type two countries, such as "poland to cuba 2"'
    end

    def countries
      moves.map { |move| move.instruction.from }.uniq
    end

    private

    def answer_for(text)
      *names, amount = text.match(/\A(.+?) to (.+?)(?: ?(\d+))?\z/)&.captures

      unclear help if names.empty?

      all      = Names.new(game.countries.map(&:name), "countries")
      from, to = names.map { |name| all.find(name) }
      amount   = (amount || 1).to_i

      move = Move.new(
        player:      moves.first.player,
        instruction: Instructions::RelocateInfluence.new(
          influence: moves.first.instruction.influence, amount: amount, from: from, to: to
        )
      )

      return confirm([move]) if game.engine.accepts?(move)

      unclear "You can't move #{amount} from #{from} to #{to}"
    end

  end

  # Shows a player what they are about to do, before it counts.
  #
  # Return is enough for influence, as there can be a lot of it. A card, or anything that
  # rolls the die, needs a "y", so that pressing return twice can't start a war.

  class ConfirmQuestion < Question

    def initialize(game, moves, title:, help: nil)
      super(game, moves, title: title)

      @help = help
    end

    def choices
      { "y" => "yes", BACK => "go back" }
    end

    def help
      careful? ? @help : "Press return for yes"
    end

    def about
      instruction = moves.first.instruction

      game.cards.find_by_ref(instruction.card_ref) if instruction.respond_to?(:card_ref)
    end

    def countries
      moves.flat_map do |move|
        %i(country_name from to).filter_map do |name|
          move.instruction.send(name) if move.instruction.respond_to?(name)
        end
      end
    end

    def answer(text)
      case text.strip.downcase
      when "y", "yes"           then moves
      when BACK, "back", "n", "no" then Question.for(game)
      when ""
        careful? ? unclear("Type y or b") : moves
      else
        unclear "Type y or b"
      end
    end

    private

    def careful?
      moves.none? { |move| move.instruction.respond_to?(:amount) }
    end

  end
end
