module CommandLine

  # Everything that is in effect, with what each event does, and each bonus from the space
  # race. The page doesn't have room for all of that, see InPlay. Both players know it.

  class Effects

    def initialize(game, style:)
      @game  = game
      @style = style
    end

    def lines
      lists = {
        "IN EFFECT"  => describe(@game.events_in_effect.effects),
        "SPACE RACE" => space_race,
        "THIS TURN"  => describe(this_turn)
      }.reject { |_, effects| effects.empty? }

      return ["Nothing is in effect."] if lists.empty?

      lists.flat_map { |title, effects| [@style.apply(:heading, title), *effects] }
    end

    private

    def describe(effects)
      effects.map { |card_ref, effect| "#{name(card_ref)}: #{effect}" }
    end

    def space_race
      SpaceRace::BONUSES.filter_map do |space, bonus|
        player = @game.space_race.bonus_holder(space)

        "The #{player} can #{bonus}." if player
      end
    end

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
