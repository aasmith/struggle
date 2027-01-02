module CommandLine

  # Lists the cards that are in play right now, which both players know about: the events in
  # effect, and whatever is being played. Goes below the board, as there can be a lot of
  # them in a long game. Also has the bonuses from the space race, as they matter in the
  # same way.

  class InPlay

    TITLE = 11

    # What the player with each bonus on the space race can do, in only a few words. See
    # Effects for the rest.
    BONUSES = {
      SpaceRace::ANIMAL_IN_SPACE       => "2 attempts a turn",
      SpaceRace::MAN_IN_EARTH_ORBIT    => "sees the %{opponent} headline first",
      SpaceRace::EAGLE_BEAR_HAS_LANDED => "can discard a held card",
      SpaceRace::SPACE_STATION         => "extra action round"
    }

    def initialize(game, width:, style:)
      @game  = game
      @width = width
      @style = style
    end

    def lines
      lists.flat_map do |title, items|
        Text.with_title(
          heading(title), Text.flow(items, @width - TITLE, gap: " "), TITLE
        )
      end
    end

    # The same, but the lists are next to each other, for when there isn't much room.

    def short_lines
      items = lists.flat_map do |title, (first, *rest)|
        *others, last = ["#{heading(title)} #{first}", *rest]

        [*others, "#{last}  "]
      end

      Text.flow(items, @width, gap: " ").map(&:rstrip)
    end

    # Each list on a single line, however long it is, for something else to wrap.

    def long_lines
      lists.map { |title, items| "#{heading(title)}  #{items.join(" ")}" }
    end

    # The titles, with what goes next to them. Leaves out any that are empty.

    def lists
      lists = {
        "PLAYING"    => playing,
        "HEADLINES"  => headlines,
        "IN EFFECT"  => @game.events_in_effect.map { |ref| name(ref) },
        "SPACE RACE" => space_race,
        "THIS TURN"  => this_turn
      }

      lists.reject { |_, items| items.empty? }.transform_values do |items|
        *others, last = items

        [*others.map { |item| "#{item}," }, last]
      end
    end

    def playing
      @game.current_cards.map(&:name)
    end

    # Only says that a player has chosen, until both of the headlines are revealed. There
    # aren't any outside of the headline phase.

    def headlines
      [US, USSR].filter_map do |player|
        status = @game.headlines.status(player)

        "#{player}: #{status}" unless status == "none"
      end
    end

    # Only one player can have any, as they have to be ahead. So it only says who that is
    # once.

    def space_race
      bonuses = BONUSES.select { |space, _| @game.space_race.bonus_holder(space) }

      return [] if bonuses.empty?

      player = @game.space_race.bonus_holder(bonuses.keys.first)

      first, *rest = bonuses.values.map { |bonus| bonus % { opponent: player.opponent } }

      ["#{player}: #{first}", *rest]
    end

    def this_turn
      [US, USSR].flat_map do |player|
        @game.events_this_turn.details(player).map do |ref, modifier|
          "#{player}: #{name(ref)}#{region(modifier)}"
        end
      end
    end

    # Some events depend on a region that a player chose.

    def region(modifier)
      " in #{modifier.region_name}" if InfluenceRestriction === modifier
    end

    def heading(title)
      @style.apply :heading, title.ljust(TITLE - 2)
    end

    def name(card_ref)
      @game.cards.find_by_ref(card_ref).name
    end

  end
end
