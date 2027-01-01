require "helper"
require "every_instruction"

# How moves are described to the players, in the menus and in the log.

class DescriptionsTest < Struggle::Test

  I = Instructions
  C = Events::CardEvents

  # Anything that a player can choose has to have a description, and EveryInstruction has
  # one of each. An instruction that isn't a choice doesn't need one.
  def test_every_kind_of_move_has_a_description
    game = Game.new

    instructions = EveryInstruction.new(game).fixed(US) + [
      add_influence(US, "Italy"), remove_influence(US, "Italy"),
      I::RelocateInfluence.new(
        influence: US, amount: 1, from: "Italy", to: "France"
      )
    ]

    # The arbitrator describes what this one means.
    instructions.reject! { |instruction| I::Noop === instruction }

    instructions.each do |instruction|
      game.injector.inject(instruction)

      assert_match(/\A[A-Z][^#<]+\z/, instruction.describe)
    end

    described = ObjectSpace.each_object(Class).select do |klass|
      klass < Instruction && klass.name && klass != I::WarInvasion &&
        klass.instance_method(:describe).owner != Instruction
    end

    assert_equal described.map(&:name).sort,
      instructions.map { |i| i.class.name }.uniq.sort
  end

  ## Playing a card

  def test_playing_a_card
    game = Game.new
    start_action_round game, USSR, holding: %w(Fidel)
    game.countries.find("Iran").add_influence(US, 1)
    game.china_card.use

    assert_equal [
      "Play Fidel for a coup (2 ops)",
      "Play Fidel for realignment (2 ops)",
      "Play Fidel for influence (2 ops)",
      "Play Fidel for the space race",
      "Play Fidel for the event"
    ], descriptions(game)
  end

  def test_card_worth_a_single_point
    assert_plays US, "CiaCreated", "Play CIA Created for influence (1 op)"
  end

  def test_opponents_event_happens_as_well
    game = Game.new
    start_action_round game, USSR, holding: %w(DuckAndCover)
    game.countries.find("Iran").add_influence(US, 1)
    game.china_card.use

    event = "The US event happens as well."

    assert_equal [
      "Play Duck and Cover for a coup (3 ops). #{event}",
      "Play Duck and Cover for realignment (3 ops). #{event}",
      "Play Duck and Cover for influence (3 ops). #{event}",
      "Play Duck and Cover for the space race",
      "Play Duck and Cover for the event"
    ], descriptions(game)

    # It has already happened by the second half.
    assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", EVENT)

    assert_includes descriptions(game),
      "Play Duck and Cover for influence (3 ops)"
  end

  # NATO needs another event first.
  def test_opponents_event_does_not_happen_if_it_is_prevented
    assert_plays USSR, "Nato", "Play NATO for influence (4 ops)"
  end

  def test_opponents_event_does_not_happen_with_un_intervention
    game = game_with_event("UnIntervention")
    give_cards game, USSR, "DuckAndCover"

    assert_includes descriptions(game),
      "Play Duck and Cover for influence (3 ops)"
  end

  ## What a card is worth

  def test_modified_operations
    game = Game.new
    put_in_effect game, "Containment", by: US

    assert_plays US, "FormosanResolution",
      "Play Formosan Resolution for influence (3 modified ops)", game: game
  end

  # They cancel each other out.
  def test_operations_that_end_up_the_same
    game = Game.new
    put_in_effect game, "Containment",   by: US
    put_in_effect game, "RedScarePurge", by: USSR

    assert_plays US, "FormosanResolution",
      "Play Formosan Resolution for influence (2 ops)", game: game
  end

  def test_bonus_for_a_region
    assert_plays USSR, nil,
      "Play The China Card for influence (4 ops, or 5 in Asia)"
  end

  # Southeast Asia is a part of Asia, so gets both.
  def test_bonuses_for_two_regions
    game = Game.new
    put_in_effect game, "VietnamRevolts", by: USSR
    put_in_effect game, "RedScarePurge",  by: US

    assert_plays USSR, nil,
      "Play The China Card for influence (3 modified ops, 4 in Asia, or 5 in " \
      "Southeast Asia)", game: game
  end

  ## Other moves

  def test_headline
    game = Game.new
    give_cards game, US, "Fidel"
    game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: US)

    assert_equal ["Headline Fidel"], descriptions(game)
  end

  def test_instructions_that_describe_themselves
    game = Game.new

    {
      "Discard Fidel"                     => discard(US, "Fidel"),
      "Take Fidel from the discards"      =>
        I::ReclaimCard.new(player: US, card_ref: "Fidel"),
      "Give up Fidel"                     =>
        C::MissileEnvy::ExchangeCard.new(player: US, card_ref: "Fidel"),
      "Add 1 influence to Italy"          => add_influence(US, "Italy"),
      "Remove 2 US influence from Italy"  => remove_influence(US, "Italy", 2),
      "Move 1 influence from Poland to Cuba" =>
        I::RelocateInfluence.new(
          influence: USSR, amount: 1, from: "Poland", to: "Cuba"
        ),
      "Attempt a coup in Iran"            =>
        I::Coup.new(player: US, country_name: "Iran"),
      "Roll for realignment in Iran"      =>
        I::Realignment.new(player: US, country_name: "Iran"),
      "Invade Pakistan"                   =>
        C::IndoPakistaniWar::Invasion.new(country_name: "Pakistan"),
      "Use the operations for a coup"     =>
        I::FreeMove.new(player: US, operation: COUP),
      "Raise DEFCON by 1"                 => I::ImproveDefcon.new(amount: 1),
      "Lower DEFCON by 1"                 => I::DegradeDefcon.new,
      "Set DEFCON to 3"                   => I::SetDefcon.new(amount: 3),
      "Choose Europe"                     =>
        C::Chernobyl::DesignateRegion.new(region_name: Europe),
      "Remove 2 influence from Turkey, to end the crisis" =>
        C::CubanMissileCrisis::RemoveMissiles.new(
          player: US, country_name: "Turkey"
        )
    }.each do |text, instruction|
      game.injector.inject(instruction)

      assert_equal text, instruction.describe
    end
  end

  def test_aldrich_ames_remix_says_whose_card_it_is
    game = game_with_event("AldrichAmesRemix")
    give_cards game, US, "Fidel"

    assert_equal ["Discard Fidel from the US hand"], descriptions(game)
  end

  # The USSR is playing the card.
  def test_olympic_games
    assert_equal [
      "Take part in the Olympic Games",
      "Boycott the Olympic Games, which lowers DEFCON and gives the USSR 4 ops"
    ], descriptions(game_with_event("OlympicGames"))
  end

  def test_wargames
    game = Game.new
    game.defcon.set(2)
    play_event game, "Wargames"

    expected = ["Give the US 6 VP, and end the game", "Don't end the game"]

    assert_equal expected, descriptions(game)

    # Even if nobody has checked that they are legal.
    assert_equal expected, game.possible_moves.map { |move| game.describe(move) }
  end

  ## Passing means something different each time

  def test_passing_with_nothing_to_play
    game = Game.new
    start_action_round game, US

    assert_equal ["Pass"], descriptions(game)
  end

  def test_events_describe_what_happens_otherwise
    assert_passes "Don't discard, and lose all US influence in West Germany",
      game_with_event("Blockade")

    assert_passes "Don't discard, and let the USSR double its influence in two " \
                  "countries", game_with_event("LatinAmericanDebtCrisis")
  end

  def test_returning_a_card_to_the_ussr
    game = Game.new
    give_cards game, USSR, "Fidel"
    play_event game, "GrainSalesToSoviets"

    assert_passes "Return the card, and use 2 ops instead", game

    put_in_effect_now game, OpsModifier.new(amount: 1), US

    assert_passes "Return the card, and use 3 modified ops instead", game
  end

  def test_turning_something_down
    assert_passes "Don't use the operations", game_with_event("AbmTreaty")
    assert_passes "Leave DEFCON as it is",
      game_with_event("HowILearnedToStopWorrying")

    game = Game.new
    game.engine.add_work_item Arbitrators::AdjustDefcon.new(player: US)
    assert_passes "Leave DEFCON as it is", game

    game = game_with_event("SaltNegotiations")
    game.discards << game.cards.find_by_ref("Fidel")
    assert_passes "Don't take a card", game

    game = game_with_event("Junta")
    assert_move_accepted game, USSR, add_influence(USSR, "Cuba", 2)
    game.countries.find("Cuba").add_influence(US, 1)
    assert_passes "Decline", game
  end

  def test_stopping_early
    game = game_with_event("AskNotWhatYourCountry")
    give_cards game, US, "Fidel", "Nato"
    assert_passes "Don't discard a card", game

    assert_move_accepted game, US, discard(US, "Fidel")
    assert_passes "Stop discarding", game

    game = game_with_event("DeStalinization")
    game.countries.find("Poland").add_influence(USSR, 1)
    assert_passes "Stop moving influence", game

    { Arbitrators::AddInfluence    => "Stop adding influence",
      Arbitrators::RemoveInfluence => "Stop removing influence"
    }.each do |arbitrator, text|
      game = Game.new
      game.countries.find("Italy").add_influence(US, 1)

      game.engine.add_work_item arbitrator.new(
        player: US, influence: US, country_names: %w(Italy), total_influence: 2,
        optional: true
      )

      assert_passes text, game
    end
  end

  # Turns down both of them to begin with. After that, it's up to the one that was chosen.
  def test_choice_between_arbitrators
    game = Game.new
    game.countries.find("Italy").add_influence(US, 2)

    remove = Arbitrators::RemoveInfluence.new(
      player: USSR, influence: US, country_names: %w(Italy), total_influence: 2,
      optional: true
    )

    coup = Arbitrators::Coup.new(
      player: USSR, ops_counter: OpsCounter.new(2), country_names: %w(Italy)
    )

    game.engine.add_work_item Arbitrators::Proxy.new(
      player: USSR, choices: [remove, coup]
    )

    assert_passes "Decline", game

    assert_move_accepted game, USSR, remove_influence(US, "Italy")

    assert_passes "Stop removing influence", game
  end

  def descriptions(game)
    game.legal_moves.map { |move| game.describe(move) }
  end

  def assert_passes(text, game)
    pass = game.legal_moves.find { |move| I::Noop === move.instruction }

    assert_equal text, game.describe(pass)
  end

  # How is playing a card for influence described?
  def assert_plays(player, card_ref, text, game: Game.new)
    start_action_round game, player, holding: [*card_ref]

    assert_includes descriptions(game), text
  end

  def put_in_effect_now(game, modifier, player)
    game.events_this_turn.add("Test", player, modifier)
  end

end
