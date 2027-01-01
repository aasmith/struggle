module CommandLine

  # Shows everything about the game that isn't on the map, and that both players know.

  class Status

    WIDTH = Board::WIDTH

    # Where the score is, between a USSR victory and a US victory.
    TRACK = 21

    def initialize(game, style:)
      @game  = game
      @style = style
    end

    def lines
      [
        @style.apply(:heading, time.ljust(WIDTH - war.size) + war),
        score,
        track,
        defcon,
        *players { |player| military_ops(player) },
        *players { |player| space_race(player) },
        "%-10s US %s, USSR %s" % ["Attempts", *players { |p| attempts(p) }],
        "%-10s %s" % ["China Card", china_card],
        "%-10s US %s, USSR %s" % ["In hand", *players { |p| game.hand(p).size }],
        "%-10s %s, %s discarded" % ["Deck", game.deck.size, game.discards.size]
      ]
    end

    ## Time

    def time
      return "GAME OVER" if game.victory.reason
      return "SETUP"     if game.turn.number.nil?

      "TURN %s, %s" % [game.turn.number, phase]
    end

    # Decides which cards are in the deck, and how many there are in a hand. There isn't
    # one before the first turn.

    def war
      turn = game.turn

      return "EARLY" if turn.early_phase?
      return "MID"   if turn.mid_phase?
      return "LATE"  if turn.late_phase?

      ""
    end

    def phase
      return "HEADLINES" if game.headline_phase.active?

      round, total = game.action_round.number, game.action_round.total

      if round > total
        "%s EXTRA ROUND" % game.phasing_player.player
      else
        "%s ROUND %s OF %s" % [game.phasing_player.player, round, total]
      end
    end

    ## Score

    def score
      "%-10s %s" % ["Score", leader]
    end

    # Who is ahead, and by how much.

    def leader
      leader = game.victory_track.leader

      return "even" unless leader

      @style.player(leader, "%s +%s" % [leader, game.victory_track.score.abs])
    end

    # The USSR wins at the left end, and the US at the right.

    def track
      position = (game.victory_track.score.clamp(-20, 20) + 20) * (TRACK - 1) / 40

      cells = Array.new(TRACK, "─")
      cells[TRACK / 2] = "┼"
      cells[position]  = "◆"

      [
        @style.player(USSR, "USSR"), cells.join, @style.player(US, "US")
      ].join(" ")
    end

    ## Bars, which are all lined up with each other

    # The value of DEFCON is also how many military ops each player needs by the end of the
    # turn, so those go below it.

    def defcon
      value = game.defcon.value

      level = if value <= 2 then :danger
              elsif value == 3 then :warning
              else :good
              end

      bar "DEFCON", value, 5, value, level
    end

    def military_ops(player)
      value = game.military_ops.value(player)

      bar "#{player} ops", value, 5, game.defcon.value, colour(player)
    end

    def space_race(player)
      value = game.space_race.position(player)

      bar "#{player} space", value, SpaceRace::MAX_POSITION, SpaceRace::MAX_POSITION,
        colour(player)
    end

    # How many times the player has tried to advance in the space race this turn, out of
    # how many they can.

    def attempts(player)
      "%s/%s" % [
        game.space_race.attempts(player), game.space_race.allowed_attempts(player)
      ]
    end

    # Filled up to the +value+, and then empty up to what is +needed+.

    def bar(name, value, size, needed, colour)
      empty = [needed - value, 0].max
      rest  = size - value - empty

      "%-10s %s%s%s  %s" % [
        name,
        @style.apply(colour, "■" * value), "□" * empty,
        @style.apply(:faint, "·" * rest) + " " * (SpaceRace::MAX_POSITION - size),
        value
      ]
    end

    # Whether it can be played now, or has to wait for the next turn.

    def china_card
      card = game.china_card

      "%s, face %s" % [
        @style.player(card.holder, card.holder), card.playable? ? "up" : "down"
      ]
    end

    private

    attr_reader :game

    def colour(player)
      player.us? ? :us : :ussr
    end

    def players(&block)
      [US, USSR].map(&block)
    end

  end
end
