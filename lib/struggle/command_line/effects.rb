module CommandLine

  # Everything that is in effect, with what each event does. The page only has room for
  # their names, see InPlay. Both players know all of this.

  class Effects

    def initialize(game, style:)
      @game  = game
      @style = style
    end

    def lines
      lists = {
        "IN EFFECT" => @game.events_in_effect.effects.to_a,
        "THIS TURN" => this_turn
      }.reject { |_, effects| effects.empty? }

      return ["Nothing is in effect."] if lists.empty?

      lists.flat_map do |title, effects|
        [
          @style.apply(:heading, title),
          *effects.map { |card_ref, effect| "#{name(card_ref)}: #{effect}" }
        ]
      end
    end

    private

    # An event that affects both players is only listed once, as it's the same for each of
    # them. It's listed again if it was played more than once, as it counts every time.

    def this_turn
      us, ussr = [US, USSR].map { |player| @game.events_this_turn.effects(player).tally }

      us.merge(ussr).flat_map { |effect, times| [effect] * times }
    end

    def name(card_ref)
      @game.cards.find_by_ref(card_ref).name
    end

  end
end
