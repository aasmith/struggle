require "helper"
require "struggle/command_line"

# What a player can type, and what it means. Most of these follow a player through their
# answers, until there are moves to make.

class QuestionsTest < Struggle::Test

  ## Cards

  # The US has to be somewhere, or the USSR has nowhere for a coup.
  def test_choose_a_card_and_then_what_it_is_for
    game = Game.new
    game.countries.find("Cuba").add_influence(US, 1)
    start_action_round game, USSR, holding: %w(Fidel DuckAndCover)

    question = ask(game)

    assert_equal "Play a card", question.title
    assert_equal %w(Fidel DuckAndCover TheChinaCard), question.card_refs
    assert_empty question.choices

    question = ask(game, "2")

    assert_equal "Use Duck and Cover for what?", question.title
    assert_equal "3 ops. The US event happens as well", question.help

    assert_equal(
      {
        "i" => "influence", "c" => "a coup", "r" => "realignment",
        "s" => "the space race (roll 1 to 3)", "e" => "the event", "b" => "go back"
      },
      question.choices
    )

    assert_moves ["Play Duck and Cover for a coup (3 ops). The US event happens as well."],
      game, "2", "c"
  end

  def test_choose_both_at_once
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel DuckAndCover)

    assert_moves ["Play Fidel for influence (2 ops)"], game, "1i"
    assert_moves ["Play Fidel for influence (2 ops)"], game, " 1  I "
  end

  # Whichever order the game lists them in.
  def test_purposes_are_always_in_the_same_order
    game = Game.new
    game.countries.find("Cuba").add_influence(US, 1)
    start_action_round game, USSR, holding: %w(Fidel)

    assert_equal %w(i c r s e b), ask(game, "1").choices.keys

    [game.legal_moves, game.legal_moves.reverse].each do |moves|
      fidel = moves.select { |move| move.instruction.card_ref == "Fidel" }

      assert_equal %w(i c r s e),
        CommandLine::PurposeQuestion.new(game, fidel).choices.keys
    end
  end

  # Typing its number is how to read a card, so that can't be enough to play it. Otherwise
  # it would depend on which card it is.
  def test_card_with_one_purpose_is_shown_first
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel AsiaScoring)

    question = ask(game, "2")

    assert_equal "Use Asia Scoring for what?", question.title
    assert_equal "AsiaScoring",                question.about.ref
    assert_equal({ "e" => "the event", "b" => "go back" }, question.choices)

    assert_moves ["Play Asia Scoring for the event"], game, "2", "e"

    # Pressing return twice isn't a way to play it either.
    ["b", ""].each { |back| assert_equal "Play a card", ask(game, "2", back).title }

    # This can't be an accident.
    assert_moves ["Play Asia Scoring for the event"], game, "2e"
    assert_unclear "\"i\" isn't one of the choices", game, "2i"
  end

  def test_headline_is_shown_first
    game = Game.new
    give_cards game, USSR, "Fidel", "Comecon"
    game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

    question = ask(game, "2")

    assert_equal "Headline Comecon?", question.title
    assert_equal "Comecon",           question.about.ref
    assert_equal({ "y" => "yes", "b" => "go back" }, question.choices)

    assert_moves ["Headline Comecon"], game, "2", "y"
    assert_moves ["Headline Comecon"], game, "2y"

    assert_equal "Choose a headline", ask(game, "2", "b").title
    assert_unclear "Type y or b", game, "2", ""
    assert_unclear "Type y or b", game, "2i"
  end

  def test_space_race_has_to_be_confirmed
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel)

    question = ask(game, "1s")

    assert_equal "Play Fidel for the space race?", question.title
    assert_equal "Roll 1 to 3 to reach Earth Satellite", question.help

    assert_moves ["Play Fidel for the space race"], game, "1s", "y"
  end

  # It depends on how far the player has got. Their opponent makes no difference.
  def test_roll_for_the_space_race
    game = Game.new
    start_action_round game, USSR, holding: %w(Nato)

    game.space_race.advance(US)

    [
      ["1 to 3", "Earth Satellite"],       ["1 to 4", "Animal in Space"],
      ["1 to 3", "Man in Space"],          ["1 to 4", "Man in Earth Orbit"],
      ["1 to 3", "Lunar Orbit"],           ["1 to 4", "Eagle/Bear has Landed"],
      ["1 to 3", "Space Shuttle"],         ["1 to 2", "Space Station"]
    ].each do |roll, space|
      assert_equal "the space race (roll #{roll})", ask(game, "1").choices["s"]
      assert_equal "Roll #{roll} to reach #{space}", ask(game, "1s").help

      game.space_race.advance(USSR)
    end

    # There's nowhere left to go.
    refute_includes ask(game, "1").choices, "s"
  end

  def test_unknown_cards
    game = Game.new
    start_action_round game, US, holding: %w(Fidel)

    assert_unclear "There is no card 2",        game, "2"
    assert_unclear "There is no card 0",        game, "0"
    assert_unclear "Type the number of a card", game, "fidel"
    assert_unclear "Type one of the choices",   game, ""
  end

  # A scoring card in the hand can't be discarded, but it's still numbered.
  def test_card_that_can_not_be_used
    game = Game.new
    give_cards game, US, "AsiaScoring", "DuckAndCover"

    game.engine.add_work_item Arbitrators::DiscardToPrevent.new(
      player: US, minimum_value: 3, prevents: EmptyInstruction.new,
      passing: "Don't discard"
    )

    question = ask(game)

    assert_equal %w(DuckAndCover), question.card_refs
    assert_equal %w(pass),         question.choices.keys

    assert_equal "Discard Duck and Cover?", ask(game, "2").title
    assert_moves ["Discard Duck and Cover"], game, "2", "y"

    # There's nothing to do with it, but the player can read it.
    reading = ask(game, "1")

    assert_equal "Asia Scoring can't be used right now (worth too little)", reading.title
    assert_equal card(game, "AsiaScoring"), reading.about
    assert_equal({ "b" => "go back" },      reading.choices)

    ["b", ""].each { |back| assert_equal question.title, ask(game, "1", back).title }

    assert_unclear "Type b to go back", game, "1", "y"

    assert_unclear "Asia Scoring can't be used right now (worth too little)", game, "1e"
  end

  # The USSR can see the US hand, so those cards have numbers as well.
  def test_cards_that_belong_to_the_other_player
    game = Game.new
    give_cards game, USSR, "Fidel"
    give_cards game, US,   "Nato"
    game.events_this_turn.add "AldrichAmesRemix", US, RevealedHand.new

    game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

    assert_equal "The China Card can't be used right now (not a headline)",
      ask(game, "2").title

    assert_equal "NATO can't be used right now (in the US hand)", ask(game, "3").title
  end

  def test_why_an_event_is_not_possible
    game = Game.new
    put_in_effect game, "CampDavidAccords", by: US
    start_action_round game, USSR, holding: %w(ArabIsraeliWar)

    question = ask(game, "1")

    refute_includes question.choices, "e"
    assert_match(/\A2 ops\. .*Camp David Accords/, question.help)

    # Only for the card that was chosen, which doesn't have to be the first one.
    game = Game.new
    put_in_effect game, "CampDavidAccords", by: US
    start_action_round game, USSR, holding: %w(Fidel ArabIsraeliWar)

    assert_equal "2 ops", ask(game, "1").help
    assert_match(/Camp David Accords/, ask(game, "2").help)
  end

  # There's no event to explain.
  def test_the_china_card
    game = Game.new
    start_action_round game, USSR

    question = ask(game, "1")

    assert_equal %w(i s b), question.choices.keys
    assert_equal "4 ops, or 5 in Asia", question.help
  end

  # The event is only for using the operations of an opponent's card.
  def test_card_that_can_be_discarded_instead
    game = Game.new
    give_cards game, US, "Fidel"
    play_event game, "UnIntervention", player: US

    question = ask(game, "1")

    assert_equal "nothing, and discard it", question.choices.fetch("d")
    assert_equal %w(i d b), question.choices.keys
    assert_moves ["Discard Fidel"], game, "1d"
  end

  # Cards are worth nothing in the space race, and that's all there is to choose from.
  def test_purposes_without_operations
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel)

    moves = game.legal_moves.select do |move|
      [SPACE, EVENT].include?(move.instruction.card_action) &&
        move.instruction.card_ref == "Fidel"
    end

    assert_equal "", CommandLine::PurposeQuestion.new(game, moves).help
  end

  def test_tenth_card
    game = Game.new
    cards = game.cards.select { |card| card.side == US }.first(12).map(&:ref)
    start_action_round game, US, holding: cards

    assert_moves [/\APlay #{game.cards.find_by_ref(cards[11]).name} for the event/],
      game, "12e"
  end

  # Return is enough to choose it, but not to play it.
  def test_only_one_card
    game = Game.new
    start_action_round game, US, holding: %w(AsiaScoring)

    assert_equal "Use Asia Scoring for what?", ask(game, "").title
    assert_equal "Play a card",                ask(game, "", "").title

    assert_moves ["Play Asia Scoring for the event"], game, "", "e"
  end

  # They aren't in a hand, so they have to be listed.
  def test_cards_from_the_discards
    game = game_with_event("StarWars")
    give_cards game, US, "Nato"
    game.space_race.advance US
    game.discards.merge [card(game, "Fidel"), card(game, "DuckAndCover")]

    question = ask(game)

    assert_empty question.card_refs
    assert_equal({ "2" => "Fidel", "3" => "Duck and Cover" }, question.choices)

    assert_equal "DuckAndCover", ask(game, "3").about.ref
    assert_moves ["Play Duck and Cover for the event"], game, "3", "e"
  end

  # The numbers carry on from the player's own hand, so the same number can't mean two
  # cards. The USSR has The China Card as well.
  def test_cards_from_a_revealed_hand
    game = Game.new
    give_cards game, USSR, "Fidel"
    give_cards game, US,   "Nato", "DuckAndCover"
    play_event game, "AldrichAmesRemix"

    question = ask(game)

    assert_equal %w(Nato DuckAndCover), question.card_refs
    assert_empty question.choices

    assert_equal "Fidel can't be used right now (not in the US hand)", ask(game, "1").title
    assert_moves ["Discard NATO from the US hand"],           game, "3", "y"
    assert_moves ["Discard Duck and Cover from the US hand"], game, "4", "y"
  end

  ## Influence

  def test_influence_in_several_countries
    game = setup_game

    question = ask(game, "east g 4, poland 2")

    assert_equal "Add 4 influence to East Germany, 2 to Poland?", question.title
    assert_equal ["East Germany", "Poland"], question.countries
    assert_equal "Press return for yes", question.help
    assert_equal({ "y" => "yes", "b" => "go back" }, question.choices)

    ["", "y", "yes", " Y "].each do |yes|
      assert_moves ["Add 4 influence to East Germany", "Add 2 influence to Poland"],
        game, "east g 4, poland 2", yes
    end
  end

  def test_influence_without_an_amount
    game = setup_game

    assert_moves ["Add 1 influence to Poland", "Add 1 influence to Hungary"],
      game, "poland,hungary", ""
  end

  # Spaces and commas don't have to be exact.
  def test_untidy_typing
    game = setup_game

    [
      "east germany 4, poland 2", " EAST   GERMANY  4 ,, poland2, ", "east g4,poland 2"
    ].each do |typed|
      assert_moves ["Add 4 influence to East Germany", "Add 2 influence to Poland"],
        game, typed, ""
    end

    assert_unclear 'There is no ""',          game, "4"
    assert_unclear 'There is no "-"',         game, "-"
    assert_unclear "It can't be 12 for Poland", game, "poland 12"
    assert_unclear "It can't be 8 for Poland",  game, "poland 08"
  end

  # Checked before any of it is placed, so that it can't be left half done.
  def test_too_much_influence
    game = setup_game

    assert_unclear "That's more than you have left", game, "poland 4, hungary 3"
    assert_unclear "It can't be 7 for Poland",       game, "poland 7"
    assert_unclear "It can't be 0 for Poland",       game, "poland 0"

    assert_influence game, "Poland"
    assert_influence game, "Hungary"
  end

  def test_impossible_countries
    game = setup_game

    assert_unclear "Italy isn't possible right now", game, "poland, italy"
    assert_unclear "Poland is there twice",          game, "poland, pol 2"
    assert_unclear 'There is no "narnia"',           game, "narnia"
    assert_unclear 'Type countries, such as "italy 2, poland"', game, ","
  end

  def test_removing_influence
    game = Game.new
    game.countries.find("Poland").add_influence(USSR, 2)
    game.countries.find("Hungary").add_influence(USSR, 2)

    game.engine.add_work_item Arbitrators::RemoveInfluence.new(
      player: US, influence: USSR, country_names: %w(Poland Hungary), total_influence: 3
    )

    assert_equal "Remove 2 USSR influence from Poland, 1 from Hungary?",
      ask(game, "poland 2, hungary").title
  end

  # This is for all of the influence in a country, so a player doesn't have to say how
  # much that is.
  def test_erasing_influence
    game = Game.new
    game.countries.find("Poland").add_influence(US, 3)

    game.engine.add_work_item Arbitrators::EraseInfluence.new(
      player: USSR, influence: US, country_names: %w(Poland), total_countries: 1
    )

    assert_moves ["Remove 3 US influence from Poland"], game, "poland", ""
    assert_moves ["Remove 3 US influence from Poland"], game, "poland 3", ""
    assert_unclear "It can't be 2 for Poland", game, "poland 2"
  end

  def test_moving_influence
    game = Game.new
    game.countries.find("North Korea").add_influence(USSR, 3)
    play_event game, "DeStalinization"

    assert_equal ["North Korea"], ask(game).countries

    assert_equal "Move 2 influence from North Korea to Cuba?",
      ask(game, "north k to cuba 2").title

    assert_equal ["North Korea", "Cuba"], ask(game, "north k to cuba 2").countries

    assert_moves ["Move 1 influence from North Korea to Cuba"], game, "north k to cuba", ""
    assert_moves ["Move 2 influence from North Korea to Cuba"], game, "north k to cuba2", ""

    assert_unclear "You can't move 12 from North Korea to Cuba", game, "north k to cuba 12"
    assert_unclear "You can't move 8 from North Korea to Cuba",  game, "north k to cuba 08"

    assert_unclear "You can't move 3 from North Korea to Cuba", game, "north k to cuba 3"
    assert_unclear 'Type two countries, such as "poland to cuba 2"', game, "cuba"
    assert_unclear 'There is no "narnia"', game, "narnia to cuba"

    assert_moves ["Stop moving influence"], game, "pass"
  end

  ## Anything that rolls the die

  # Pressing return twice isn't enough.
  def test_coup_has_to_be_confirmed
    game = Game.new
    game.countries.find("Cuba").add_influence(US, 1)
    game.countries.find("Iran").add_influence(US, 1)

    game.engine.add_work_item Arbitrators::Coup.new(
      player: USSR, ops_counter: OpsCounter.new(2)
    )

    assert_equal "Type a country", ask(game).help

    question = ask(game, "cub")

    assert_equal "Attempt a coup in Cuba?", question.title
    assert_nil question.help

    assert_unclear "Type y or b", game, "cub", ""
    assert_unclear "Type y or b", game, "cub", "iran"
    assert_unclear "One country at a time",     game, "cuba, iran"
    assert_unclear "Leave out the number for Cuba", game, "cuba 2"

    assert_moves ["Attempt a coup in Cuba"], game, "cub", "y"
  end

  ## Going back, passing, and choosing between different things

  def test_go_back
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel)

    ["b", ""].each do |back|
      assert_equal "Play a card", ask(game, "1", back).title
    end

    ["b", "back", "n", "no"].each do |back|
      assert_equal "Play a card", ask(game, "1s", back).title
    end
  end

  # Otherwise return would be the same as passing, which is easy to do by accident.
  def test_return_is_only_enough_when_there_is_one_choice
    game = Game.new
    start_action_round game, US

    assert_equal({ "pass" => "Pass" }, ask(game).choices)
    assert_nil ask(game).help
    assert_moves ["Pass"], game, ""

    game = game_with_event("OlympicGames")

    assert_unclear "Type one of the choices", game, ""
  end

  def test_choose_a_kind_of_action_and_then_a_country
    game = Game.new
    game.countries.find("Cuba").add_influence(USSR, 1)
    play_event game, "Junta", player: US

    assert_move_accepted game, US, add_influence(US, "Haiti", 2)

    assert_equal(
      {
        "1" => "Attempt a coup", "2" => "Roll for realignment", "pass" => "Decline"
      },
      ask(game).choices
    )

    assert_equal "Roll for realignment", ask(game, "2").title
    assert_equal %w(Cuba),               ask(game, "2").countries
    assert_equal({ "b" => "go back" },   ask(game, "2").choices)
    assert_equal ask(game).choices,      ask(game, "2", "b").choices

    assert_moves ["Roll for realignment in Cuba"], game, "2", "cuba", "y"
    assert_moves ["Decline"], game, "pass"
  end

  def test_list
    game = game_with_event("OlympicGames")

    first, second = ask(game).choices.values

    assert_moves [first],  game, "1"
    assert_moves [second], game, "2"

    %w(0 3 -1 junk).each do |text|
      assert_unclear "#{text.inspect} isn't one of the choices", game, text
    end
  end

  # These can be used before any other move, so they come after the usual choices.
  def test_something_that_is_allowed_at_any_time
    game = Game.new
    game.countries.find("Cuba").add_influence(USSR, 3)
    put_in_effect game, "CubanMissileCrisis", by: US
    start_action_round game, USSR, holding: %w(Fidel)

    (key, text), *others = ask(game).choices.to_a

    assert_equal "x1", key
    assert_includes text, "Cuba"
    assert_empty others

    assert_moves [text], game, "x1"
  end

  ## Names

  def test_start_of_a_name
    {
      "west g" => "West Germany", "WEST GERMANY" => "West Germany",
      "laos"   => "Laos/Cambodia", "cambodia" => "Laos/Cambodia",
      "spain/p" => "Spain/Portugal", "saudi" => "Saudi Arabia",
      "spain - portugal" => "Spain/Portugal", "(cuba)" => "Cuba",
      "west-african-states" => "West African States"
    }.each do |typed, name|
      assert_equal name, find(typed)
    end
  end

  # Typing all of a name always works, even if it's the start of another one.
  def test_whole_name_wins
    names = CommandLine::Names.new(["Niger", "Nigeria"], "countries")

    assert_equal "Niger", names.find("niger")
  end

  # Cards from the discards have numbers as well, but only while they are on the screen.
  def test_find_a_card
    game = Game.new
    game.discards << game.cards.find_by_ref("DuckAndCover")
    start_action_round game, US, holding: %w(Fidel)

    assert_equal "Fidel", ask(game).find_card("1").ref
    assert_equal "Nato",  ask(game).find_card("nato").ref

    error = assert_raises(CommandLine::Question::Unclear) { ask(game).find_card("2") }

    assert_equal "There is no card 2", error.message

    game = Game.new
    game.discards << game.cards.find_by_ref("DuckAndCover")
    give_cards game, US, "Fidel"
    play_event game, "SaltNegotiations", player: US

    assert_equal "DuckAndCover", ask(game).find_card("2").ref
  end

  # Any more than five would be a lot to read.
  def test_names_are_listed_if_there_are_not_many
    names = %w(Aa Ab Ac Ad Ae Af)

    { 5 => '"a" could be Aa, Ab, Ac, Ad or Ae', 6 => '"a" could be 6 countries' }.
      each do |size, message|
        error = assert_raises(CommandLine::Question::Unclear) do
          CommandLine::Names.new(names.first(size), "countries").find("a")
        end

        assert_equal message, error.message
      end
  end

  def test_more_than_one_name
    {
      "korea" => '"korea" could be North Korea or South Korea',
      "so"    => '"so" could be Somalia, South Africa or South Korea',
      "s"     => /\A"s" could be \d+ countries\z/
    }.each do |typed, message|
      error = assert_raises(CommandLine::Question::Unclear) { find(typed) }

      assert_match message, error.message
    end
  end

  def find(typed)
    CommandLine::Names.new(COUNTRY_DATA.map(&:first), "countries").find(typed)
  end

  # The start of a game, when the USSR places 6 influence in Eastern Europe.
  def setup_game
    Game.new.tap do |game|
      game.engine.add_work_item Arbitrators::AddInfluence.new(
        player: USSR, influence: USSR, total_influence: 6,
        country_names: ["East Germany", "Poland", "Hungary"]
      )
    end
  end

  def card(game, ref)
    game.cards.find_by_ref(ref)
  end

  # Where the player gets to by typing these, one after the other.
  def ask(game, *typed)
    typed.reduce(CommandLine::Question.for(game)) do |question, text|
      question.answer(text)
    end
  end

  def assert_moves(descriptions, game, *typed)
    moves = ask(game, *typed)

    assert_kind_of Array, moves, "Should be finished"
    assert_equal descriptions.size, moves.size

    descriptions.zip(moves) do |description, move|
      assert_operator description, :===, game.describe(move)
    end
  end

  def assert_unclear(message, game, *typed)
    *typed, last = typed

    question = ask(game, *typed)

    error = assert_raises(CommandLine::Question::Unclear) { question.answer(last) }

    assert_equal message, error.message
  end

end
