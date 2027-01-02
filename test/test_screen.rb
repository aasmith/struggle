require "helper"
require "struggle/command_line"

# What the players see. The layout is likely to change, so most of these only look for the
# part that they are about.

class ScreenTest < Struggle::Test

  # The start of a game, once both players have placed their influence. If the layout has
  # changed on purpose, then replace this with the new one.
  def test_start_of_a_game
    game = Game.new
    game.start

    assert_move_accepted game, USSR, add_influence(USSR, "Poland", 6)
    assert_move_accepted game, US,   add_influence(US,   "Italy",  7)

    assert_equal <<~SCREEN.chomp, screen(game)
      CENTRAL AMERICA         US USSR  WESTERN EUROPE          US USSR  MIDDLE EAST             US USSR  TURN 1, HEADLINES         EARLY
      Mexico ⚔             2   .   .   Norway               4   .   .   Lebanon              1   .   .   Score      even
      Cuba ⚔               3   .   .   Denmark              3   .   .   Syria                2   .   1   USSR ──────────◆────────── US
      Guatemala            1   .   .   Sweden               4   .   .   Israel ⚔             4   1   .   DEFCON     ■■■■■     5
      El Salvador          1   .   .   United Kingdom       5   5⚑  .   Iraq ⚔               3   .   1   US ops     □□□□□     0
      Honduras             2   .   .   Canada               4   2   .   Iran ⚔               2   1   .   USSR ops   □□□□□     0
      Nicaragua            1   .   .   Benelux              3   .   .   Libya ⚔              2   .   .   US space   □□□□□□□□  0
      Haiti                1   .   .   West Germany ⚔       4   .   .   Egypt ⚔              2   .   .   USSR space □□□□□□□□  0
      Dominican Republic   1   .   .   France ⚔             3   .   .   Jordan               2   .   .   Attempts   US 0/1, USSR 0/1
      Costa Rica           3   .   .   Spain/Portugal       2   .   .   Gulf States          3   .   .   China Card USSR, face up
      Panama ⚔             2   1   .   Italy ⚔              2   7⚑  .   Saudi Arabia ⚔       3   .   .   In hand    US 8, USSR 8
                                       Turkey               2   .   .                                    Deck       19, 0 discarded
      SOUTH AMERICA           US USSR  Greece               2   .   .   AFRICA                  US USSR
      Venezuela ⚔          2   .   .                                    Morocco              3   .   .   ASIA                    US USSR
      Ecuador              2   .   .   EAST AND WEST           US USSR  Algeria ⚔            2   .   .   North Korea ⚔        3   .   3⚑
      Colombia             1   .   .   Finland              4   .   1   Tunisia              2   .   .   Afghanistan          2   .   .
      Peru                 2   .   .   Austria              4   .   .   West African States  2   .   .   South Korea ⚔        3   1   .
      Brazil ⚔             2   .   .                                    Saharan States       1   .   .   Pakistan ⚔           2   .   .
      Bolivia              2   .   .   EASTERN EUROPE          US USSR  Sudan                1   .   .   Japan ⚔              4   1   .
      Chile ⚔              3   .   .   East Germany ⚔       3   .   3⚑  Ivory Coast          2   .   .   India ⚔              3   .   .
      Paraguay             2   .   .   Poland ⚔             3   .   6⚑  Nigeria ⚔            1   .   .   Taiwan               3   .   .
      Argentina ⚔          2   .   .   Czechoslovakia       3   .   .   Ethiopia             1   .   .   Australia            4   4⚑  .
      Uruguay              2   .   .   Hungary              3   .   .   Cameroon             1   .   .
                                       Romania              3   .   .   Zaire ⚔              1   .   .   SOUTHEAST ASIA          US USSR
      IF SCORED NOW   US USSR      VP  Yugoslavia           3   .   .   Kenya                2   .   .   Burma                2   .   .
      Europe           P    P  USSR 1  Bulgaria             3   .   .   Somalia              2   .   .   Laos/Cambodia        1   .   .
      Asia             P    P  USSR 1                                   Angola ⚔             1   .   .   Thailand ⚔           2   .   .
      Africa           .    .       .  ⚔ battleground   ⚑ control       Zimbabwe             1   .   .   Vietnam              1   .   .
      Middle East      .    .       .  Presence, Domination, Control    SE African States    1   .   .   Philippines          2   1   .
      Central America  .    .       .                                   Botswana             2   .   .   Malaysia             2   .   .
      South America    .    .       .                                   South Africa ⚔       3   1   .   Indonesia            1   .   .
    SCREEN
  end

  ## The board

  def test_every_country_is_shown_once
    text = screen(Game.new)

    COUNTRY_DATA.map(&:first).each do |name|
      assert_equal 1, text.scan(/(?<![A-Za-z] )#{Regexp.escape(name)}(?: ⚔)? +\d/).size,
        name
    end
  end

  def test_countries
    game = Game.new
    game.countries.find("Poland").add_influence(US, 1)
    game.countries.find("Poland").add_influence(USSR, 4)
    game.countries.find("Haiti").add_influence(US, 12)
    game.countries.find("Canada").add_influence(US, 3)

    text = screen(game)

    assert_includes text, "Poland ⚔             3   1   4⚑"
    assert_includes text, "Haiti                1  12⚑  . "
    assert_includes text, "Canada               4   3   . "
  end

  def test_regions_that_defcon_protects
    game = Game.new

    refute_includes screen(game), "no coups"

    game.defcon.set(3)

    ["WESTERN EUROPE", "EAST AND WEST", "EASTERN EUROPE", "ASIA",
     "SOUTHEAST ASIA"].each do |title|
      assert_includes screen(game), "#{title} no coups"
    end

    refute_includes screen(game), "MIDDLE EAST no coups"
  end

  ## The status

  def test_time
    game = Game.new
    assert_includes screen(game), "SETUP"

    game.turn.start
    game.action_round.start
    game.action_round.total = 6
    game.action_round.advance

    assert_includes screen(game), "TURN 1, USSR ROUND 2 OF 6"

    game.headline_phase.active = true
    assert_includes screen(game), "TURN 1, HEADLINES"
    game.headline_phase.active = false

    5.times { game.action_round.advance }
    game.phasing_player.player = US
    assert_includes screen(game), "TURN 1, US EXTRA ROUND"

    game.victory.reason = "Wargames"
    assert_includes screen(game), "GAME OVER"
  end

  # There's always room for it, even at the end of the longest heading.
  def test_which_war
    game = Game.new
    assert_includes screen(game), "SETUP\n"

    game.turn.start
    game.action_round.start
    game.action_round.total = 8
    6.times { game.action_round.advance }

    wars = (1..10).map do
      heading = screen(game).lines.first.chomp
      game.turn.advance

      assert_equal CommandLine::Screen::WIDTH, heading.size

      heading[/OF 8 +(\w+)\z/, 1]
    end

    assert_equal %w(EARLY) * 3 + %w(MID) * 4 + %w(LATE) * 3, wars
  end

  def test_score
    {
        0 => ["even",     "USSR ──────────◆────────── US"],
        5 => ["US +5",    "USSR ──────────┼─◆──────── US"],
       20 => ["US +20",   "USSR ──────────┼─────────◆ US"],
       24 => ["US +24",   "USSR ──────────┼─────────◆ US"],
      -20 => ["USSR +20", "USSR ◆─────────┼────────── US"],
      -24 => ["USSR +24", "USSR ◆─────────┼────────── US"]
    }.each do |score, (text, track)|
      game = Game.new
      game.victory_track.award(score > 0 ? US : USSR, score.abs)

      assert_includes screen(game), "Score      #{text}"
      assert_includes screen(game), track
    end
  end

  # Each player needs as many military ops as the value of DEFCON. The US is one short.
  def test_military_ops_line_up_with_defcon
    game = Game.new
    game.defcon.set(3)
    game.military_ops.increment(US, 2)
    game.military_ops.increment(USSR, 4)

    text = screen(game)

    assert_includes text, "DEFCON     ■■■··     3"
    assert_includes text, "US ops     ■■□··     2"
    assert_includes text, "USSR ops   ■■■■·     4"
  end

  # Animal in Space, which is the second space, gives the US another attempt.
  def test_space_race
    game = Game.new
    2.times { game.space_race.advance(US) }
    game.space_race.advance(USSR)
    game.space_race.attempt(US)

    text = screen(game)

    assert_includes text, "US space   ■■□□□□□□  2"
    assert_includes text, "USSR space ■□□□□□□□  1"
    assert_includes text, "Attempts   US 1/2, USSR 0/1"
  end

  def test_cards
    game = Game.new
    give_cards game, US, "Fidel", "Nato"
    game.discards << game.cards.find_by_ref("Comecon")
    game.deck.add game.cards.first(3)

    text = screen(game)

    assert_includes text, "China Card USSR, face up"
    assert_includes text, "In hand    US 2, USSR 0"
    assert_includes text, "Deck       3, 1 discarded"

    game.china_card.transfer(US)
    game.china_card.use

    assert_includes screen(game), "China Card US, face down"
  end

  # Nuclear war has already happened, so DEFCON doesn't protect anywhere.
  def test_defcon_one
    game = Game.new
    game.defcon.set(1)

    assert_includes screen(game), "DEFCON     ■····     1"
  end

  ## Scoring

  # Only Angola is a battleground.
  def test_scoring
    game = Game.new
    take_control game, US,   "Angola"
    take_control game, US,   "Kenya"
    take_control game, USSR, "Morocco"

    text = screen(game)

    # Domination is worth 4, and the battleground 1. The USSR has 1 for presence.
    assert_includes text, "Africa           D    P    US 4"
    assert_includes text, "South America    .    .       ."
  end

  # Shuttle Diplomacy doesn't apply to Africa.
  def test_scoring_includes_events
    game = Game.new
    take_control game, USSR, "Japan"
    take_control game, USSR, "Angola"
    assert_includes screen(game), "Asia             .    P  USSR 5"

    put_in_effect game, "ShuttleDiplomacy", by: US
    assert_includes screen(game), "Asia             .    .       ."
    assert_includes screen(game), "Africa           .    P  USSR 2"

    # Only looking at it doesn't use up the event.
    assert_includes game.events_in_effect, "ShuttleDiplomacy"
  end

  def test_control_of_europe_wins_the_game
    [US, USSR].each do |player|
      game = Game.new

      ["West Germany", "France", "Italy", "East Germany", "Poland"].each do |name|
        take_control game, player, name
      end

      levels = player.us? ? "C    ." : ".    C"

      assert_includes screen(game), "Europe           #{levels}    WINS"
    end
  end

  ## Cards in play

  def test_nothing_in_play
    game = Game.new

    ["PLAYING", "HEADLINES  ", "IN EFFECT", "SPACE RACE", "THIS TURN"].each do |title|
      refute_includes screen(game), title
    end
  end

  def test_events_in_effect
    game = Game.new
    game.events_in_effect.add "MarshallPlan"
    game.events_in_effect.add "Nato"
    put_in_effect game, "RedScarePurge", by: US
    put_in_effect game, "Containment",   by: US

    assert_includes screen(game), "IN EFFECT  Marshall Plan, NATO"
    assert_includes screen(game),
      "THIS TURN  US: Containment, USSR: Red Scare/Purge"
  end

  # Only while one of the players is ahead, as nobody has it otherwise.
  def test_space_race_bonuses
    game = Game.new

    {
      2 => "2 attempts a turn",
      4 => "sees the %{opponent} headline first",
      6 => "can discard a held card",
      8 => "extra action round"
    }.each do |position, bonus|
      [US, USSR].each do |player|
        race = game.space_race

        (position - race.position(player)).times { race.advance(player) }

        # The bonuses before this one are gone by now.
        if race.position(player.opponent) < position
          text = bonus % { opponent: player.opponent }

          assert_match(/^SPACE RACE #{player}: #{text}$/, screen(game))
        else
          refute_includes screen(game), "SPACE RACE"
        end
      end
    end
  end

  # They all belong to whoever is ahead.
  def test_more_than_one_space_race_bonus
    game = Game.new

    4.times { game.space_race.advance(US) }
    game.events_in_effect.add "Nato"
    put_in_effect game, "Containment", by: US

    assert_equal [
      "IN EFFECT  NATO",
      "SPACE RACE US: 2 attempts a turn, sees the USSR headline first",
      "THIS TURN  US: Containment"
    ], screen(game).lines(chomp: true).last(3)
  end

  def test_region_chosen_for_chernobyl
    game = game_with_event("Chernobyl")

    assert_move_accepted game, US,
      Events::CardEvents::Chernobyl::DesignateRegion.new(region_name: Africa)

    game.hint

    assert_includes screen(game), "THIS TURN  USSR: Chernobyl in Africa"
  end

  def test_card_being_played
    game = Game.new
    start_action_round game, USSR, holding: %w(DuckAndCover)

    assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", EVENT)

    assert_includes screen(game), "PLAYING    Duck and Cover"
  end

  def test_headlines_are_secret_until_both_are_chosen
    game = Game.new
    game.engine.add_work_item Instructions::HeadlinePhase.new
    game.hint

    refute_includes screen(game), "HEADLINES  "

    choose_headline game, USSR, "Comecon"

    assert_includes screen(game), "HEADLINES  USSR: chosen"
    refute_includes screen(game), "Comecon"

    choose_headline game, US, "Fidel"

    # Comecon goes first, and needs the USSR to add influence.
    assert_includes screen(game), "HEADLINES  US: Fidel"
  end

  def test_long_list_of_events_is_split_between_words
    game = Game.new

    %w(WarsawPactFormed DeGaulleLeadsFrance MarshallPlan FormosanResolution
       UsJapanMutualDefensePact WillyBrandt FlowerPower CampDavidAccords
       JohnPaulIiElectedPope).each { |ref| game.events_in_effect.add ref }

    first, second = screen(game).lines(chomp: true).last(2)

    assert_match(/\AIN EFFECT  Warsaw Pact Formed, .*,\z/, first)
    assert_match(/\A {11}\S.*John Paul II Elected Pope\z/, second)

    # As many as will fit on the first line.
    next_event = second.strip[/\A[^,]+,?/]

    assert_operator first.size, :<=, 130
    assert_operator "#{first} #{next_event}".size, :>, 130
  end

  ## Colour

  def test_countries_are_coloured_by_player
    game = Game.new
    game.countries.find("Haiti").add_influence(US, 1)
    game.countries.find("Cuba").add_influence(US, 1)
    game.countries.find("Cuba").add_influence(USSR, 1)
    game.countries.find("Peru").add_influence(USSR, 2)

    text = screen(game, colour: true)

    us, ussr, faint = "\e[94m", "\e[91m", "\e[2m"
    bold, reset     = "\e[1m", "\e[0m"

    # Control is white, on the colour of the player. Only the number is bold.
    assert_includes text, "Haiti                1 " \
      "\e[1;97;44m  1#{reset}\e[97;44m⚑#{reset}#{faint}  . #{reset}"

    assert_includes text, "Peru                 2 " \
      "#{faint}  . #{reset}\e[1;97;41m  2#{reset}\e[97;41m⚑#{reset}"

    assert_includes text,
      "#{bold}Cuba ⚔              #{reset} 3 #{us}  1 #{reset}#{ussr}  1 #{reset}"
  end

  def test_defcon_is_coloured_by_how_dangerous_it_is
    { 5 => 92, 4 => 92, 3 => 93, 2 => 91, 1 => 91 }.each do |defcon, code|
      game = Game.new
      game.defcon.set(defcon)

      assert_includes screen(game, colour: true),
        "DEFCON     \e[#{code}m#{"■" * defcon}\e[0m"
    end
  end

  def test_points_and_bars_are_coloured_by_player
    { US => [94, "1;97;44"], USSR => [91, "1;97;41"] }.each do |player, codes|
      game = Game.new
      game.victory_track.award(player, 2)
      game.military_ops.increment(player, 3)
      take_control game, player, "Angola"

      text = screen(game, colour: true)

      assert_includes text, "Score      \e[#{codes.first}m#{player} +2"
      assert_includes text, "\e[#{codes.first}m■■■\e[0m"
      assert_includes text, "\e[#{codes.first}m%7s\e[0m" % "#{player} 2"

      ["West Germany", "France", "Italy", "East Germany", "Poland"].each do |name|
        take_control game, player, name
      end

      assert_includes screen(game, colour: true), "\e[#{codes.last}m   WINS"
    end
  end

  ## All of it

  def test_colour_does_not_change_the_layout
    game = Game.new
    take_control game, US, "Japan"
    take_control game, USSR, "Cuba"
    game.defcon.set(2)
    game.victory_track.award(US, 3)

    colour = screen(game, colour: true)

    assert_includes colour, "\e["

    assert_equal screen(game).lines.map(&:rstrip),
      colour.gsub(CommandLine::Style::ESCAPE, "").lines.map(&:rstrip)
  end

  def test_fits_in_the_window
    game = Game.new

    # Asia is worth more than 10 points to the USSR.
    ["North Korea", "South Korea", "Japan", "India", "Pakistan", "Thailand",
     "Burma"].each { |name| take_control game, USSR, name }

    assert_includes screen(game), "USSR 16"
    assert_operator screen(game).lines(chomp: true).map(&:size).max, :<=, 130
  end

  def screen(game, colour: false)
    CommandLine::Screen.new(
      game, style: CommandLine::Style.new(enabled: colour)
    ).to_s
  end

end
