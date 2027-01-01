require "helper"

# What each arbitrator says that the player could do. Random games check that nothing is
# left out, see EveryInstruction.

class ArbitratorTests::PossibleInstructionsTest < Struggle::Test

  I = Instructions

  NOOP = I::Noop.new

  ## Cards

  def test_first_half_of_playing_a_card
    game = Game.new
    start_action_round game, US, holding: %w(Fidel AsiaScoring)

    assert_lists game, [
      play_card(US, "Fidel", COUP),
      play_card(US, "Fidel", REALIGNMENT),
      play_card(US, "Fidel", INFLUENCE),
      play_card(US, "Fidel", SPACE),
      play_card(US, "Fidel", EVENT),
      play_card(US, "AsiaScoring", EVENT),
      NOOP
    ]
  end

  # The China Card doesn't have an event, and isn't part of the hand.
  def test_the_china_card
    game = Game.new
    start_action_round game, USSR

    assert_lists game, [
      play_card(USSR, "TheChinaCard", COUP),
      play_card(USSR, "TheChinaCard", REALIGNMENT),
      play_card(USSR, "TheChinaCard", INFLUENCE),
      play_card(USSR, "TheChinaCard", SPACE),
      NOOP
    ]

    game.china_card.use

    assert_lists game, [NOOP]
  end

  def test_second_half_of_playing_a_card
    game = Game.new
    start_action_round game, USSR, holding: %w(DuckAndCover Fidel)

    assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", EVENT)

    assert_lists game, [
      play_card(USSR, "DuckAndCover", COUP),
      play_card(USSR, "DuckAndCover", REALIGNMENT),
      play_card(USSR, "DuckAndCover", INFLUENCE),
      NOOP
    ]
  end

  def test_second_half_after_using_the_operations
    game = Game.new
    start_action_round game, USSR, holding: %w(TrumanDoctrine Fidel)

    assert_move_accepted game, USSR,
      play_card(USSR, "TrumanDoctrine", INFLUENCE)

    assert_move_accepted game, USSR, add_influence(USSR, "Poland")

    assert_lists game, [play_card(USSR, "TrumanDoctrine", EVENT), NOOP]
  end

  # Nasser isn't worth enough to be discarded.
  def test_trapped_player
    game = Game.new
    put_in_effect game, "BearTrap", by: US
    start_action_round game, USSR, holding: %w(Fidel Nasser AsiaScoring)

    assert_lists game, [
      discard(USSR, "Fidel"), play_card(USSR, "AsiaScoring", EVENT), NOOP
    ]
  end

  # The US draws a card from the USSR hand, and can use UN Intervention with it.
  def test_card_drawn_by_grain_sales
    game = Game.new
    give_cards game, USSR, "Fidel"
    play_event game, "GrainSalesToSoviets"

    assert_lists game, [
      play_card(US, "Fidel", COUP),
      play_card(US, "Fidel", REALIGNMENT),
      play_card(US, "Fidel", INFLUENCE),
      play_card(US, "Fidel", SPACE),
      play_card(US, "Fidel", EVENT),
      play_card(US, "UnIntervention", EVENT),
      NOOP
    ]
  end

  def test_un_intervention_drawn_by_grain_sales_is_only_listed_once
    game = Game.new
    give_cards game, USSR, "UnIntervention"
    play_event game, "GrainSalesToSoviets"

    events = game.hint.possible_instructions.grep(I::PlayCard).
      count { |play| play.card_action == EVENT }

    assert_equal 1, events
  end

  def test_headline
    game = Game.new
    give_cards game, US, "Fidel", "UnIntervention"
    game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: US)

    assert_lists game, [
      I::ChooseHeadline.new(player: US, card_ref: "Fidel"),
      I::ChooseHeadline.new(player: US, card_ref: "UnIntervention")
    ]
  end

  def test_discarding
    %w(Blockade AskNotWhatYourCountry).each do |card_ref|
      game = game_with_event(card_ref)
      give_cards game, US, "DuckAndCover", "Fidel"

      assert_lists game, [
        discard(US, "DuckAndCover"), discard(US, "Fidel"), NOOP
      ]
    end
  end

  def test_taking_a_card_from_the_discards
    game = game_with_event("SaltNegotiations")
    game.discards << game.cards.find_by_ref("Fidel")

    assert_lists game, [
      I::ReclaimCard.new(player: USSR, card_ref: "Fidel"), NOOP
    ]
  end

  ## Influence

  def test_adding_influence
    game = Game.new

    game.engine.add_work_item Arbitrators::AddInfluence.new(
      player: USSR, influence: USSR, country_names: %w(Cuba Haiti),
      total_influence: 3
    )

    assert_lists game, [
      add_influence(USSR, "Cuba"), add_influence(USSR, "Haiti")
    ]
  end

  # The USSR can stop early.
  def test_removing_influence
    game = Game.new
    game.countries.find("Italy").add_influence(US, 2)

    game.engine.add_work_item Arbitrators::RemoveInfluence.new(
      player: USSR, influence: US, country_names: %w(Italy France),
      total_influence: 3, optional: true
    )

    assert_lists game, [
      remove_influence(US, "Italy"), remove_influence(US, "France"), NOOP
    ]
  end

  def test_removing_all_influence
    game = Game.new
    game.countries.find("Italy").add_influence(USSR, 1)
    game.countries.find("Spain/Portugal").add_influence(USSR, 1)
    game.countries.find("France").add_influence(USSR, 2)

    game.engine.add_work_item Arbitrators::EraseInfluence.new(
      player: US, influence: USSR, country_names: %w(Italy France),
      total_countries: 1
    )

    assert_lists game, [
      remove_influence(USSR, "Italy", 1), remove_influence(USSR, "France", 2)
    ]
  end

  # Where it can go depends on the rules, so every country is listed.
  def test_influence_from_operations
    game = Game.new
    start_action_round game, US, holding: %w(DuckAndCover)

    assert_move_accepted game, US, play_card(US, "DuckAndCover", INFLUENCE)

    assert_lists game,
      all_countries(game).map { |name| add_influence(US, name) }
  end

  def test_moving_influence
    game = game_with_event("DeStalinization")
    game.countries.find("Poland").add_influence(USSR, 2)
    game.countries.find("Cuba").add_influence(USSR, 1)

    expected = %w(Cuba Poland).product(all_countries(game)).map do |from, to|
      I::RelocateInfluence.new(influence: USSR, amount: 1, from: from, to: to)
    end

    assert_lists game, [*expected, NOOP]
  end

  ## Operations

  def test_free_move
    game = Game.new
    game.engine.add_work_item Arbitrators::FreeMove.new(
      player: US, ops: 2, only: [INFLUENCE, COUP]
    )

    assert_lists game, [
      I::FreeMove.new(player: US, operation: INFLUENCE),
      I::FreeMove.new(player: US, operation: COUP),
      NOOP
    ]
  end

  def test_coups_and_realignment
    [
      [Arbitrators::Coup, I::Coup], [Arbitrators::Realignment, I::Realignment]
    ].each do |arbitrator, instruction|
      game = Game.new
      game.countries.find("Cuba").add_influence(USSR, 1)

      options = { player: US, ops_counter: OpsCounter.new(2) }

      game.engine.add_work_item(
        arbitrator.new(**options, country_names: %w(Cuba Haiti)),
      )

      assert_lists game, %w(Cuba Haiti).map { |name|
        instruction.new(player: US, country_name: name)
      }

      game.engine.halt
      game.engine.add_work_item arbitrator.new(**options)

      assert_lists game, all_countries(game).map { |name|
        instruction.new(player: US, country_name: name)
      }
    end
  end

  def test_war
    game = game_with_event("IndoPakistaniWar")
    war  = Events::CardEvents::IndoPakistaniWar::Invasion

    assert_lists game, %w(India Pakistan).map { |name|
      war.new(country_name: name)
    }
  end

  ## Events with a decision of their own

  # The USSR chooses which card the US discards.
  def test_aldrich_ames_remix
    game = game_with_event("AldrichAmesRemix")
    give_cards game, US,   "Fidel", "DuckAndCover"
    give_cards game, USSR, "Comecon"

    assert_lists game, [discard(US, "Fidel"), discard(US, "DuckAndCover")]
  end

  # The US has nothing to discard, so the USSR doubles its influence.
  def test_latin_american_debt_crisis
    game = game_with_event("LatinAmericanDebtCrisis")
    game.countries.find("Chile").add_influence(USSR, 2)
    game.countries.find("Peru").add_influence(USSR, 3)

    assert_move_accepted game, US, NOOP

    doubled = game.hint.possible_instructions.
      select { |instruction| instruction.amount > 0 }.
      map    { |instruction| describe(instruction) }

    assert_equal(
      [add_influence(USSR, "Peru", 3), add_influence(USSR, "Chile", 2)].
        map { |instruction| describe(instruction) },
      doubled
    )
  end

  # Both cards are worth 3 ops, so the US chooses between them.
  def test_missile_envy
    game = game_with_event("MissileEnvy")
    give_cards game, US, "DuckAndCover", "Fidel", "FiveYearPlan"

    exchange = Events::CardEvents::MissileEnvy::ExchangeCard

    assert_lists game, [
      exchange.new(player: US, card_ref: "DuckAndCover"),
      exchange.new(player: US, card_ref: "FiveYearPlan")
    ]
  end

  def test_star_wars
    game = game_with_event("StarWars")
    game.space_race.advance(US)
    game.discards << game.cards.find_by_ref("Fidel")

    assert_lists game, [play_card(US, "Fidel", EVENT)]
  end

  # The card can be discarded instead of using its operations.
  def test_un_intervention
    game = game_with_event("UnIntervention")
    give_cards game, USSR, "DuckAndCover"

    assert_lists game, [
      play_card(USSR, "DuckAndCover", INFLUENCE),
      play_card(USSR, "DuckAndCover", COUP),
      play_card(USSR, "DuckAndCover", REALIGNMENT),
      discard(USSR, "DuckAndCover")
    ]
  end

  ## Other choices

  def test_regions
    region = Events::CardEvents::Chernobyl::DesignateRegion

    assert_lists game_with_event("Chernobyl"), REGIONS.map { |name|
      region.new(region_name: name)
    }
  end

  def test_changing_defcon_by_one
    game = Game.new
    game.engine.add_work_item Arbitrators::AdjustDefcon.new(player: US)

    assert_lists game,
      [I::ImproveDefcon.new(amount: 1), I::DegradeDefcon.new, NOOP]
  end

  def test_setting_defcon
    levels = [1, 2, 3, 4, 5].map { |amount| I::SetDefcon.new(amount: amount) }

    assert_lists game_with_event("HowILearnedToStopWorrying"), [*levels, NOOP]
  end

  def test_basic_choice
    olympics = Events::CardEvents::OlympicGames

    assert_lists game_with_event("OlympicGames"),
      [olympics::Participate.new, olympics::Boycott.new]
  end

  # Either of the arbitrators, until the first move decides which one it is.
  def test_choice_between_arbitrators
    game = game_with_event("SouthAfricanUnrest")

    assert_lists game,
      ["South Africa", "Angola", "Botswana"].
        map { |name| add_influence(USSR, name) }

    assert_move_accepted game, USSR, add_influence(USSR, "Angola")

    assert_lists game,
      %w(Angola Botswana).map { |name| add_influence(USSR, name) }
  end

  def test_choice_between_arbitrators_that_can_be_declined
    game = Game.new
    game.engine.add_work_item Arbitrators::Proxy.new(
      player: US, choices: [Arbitrators::AdjustDefcon.new(player: US)]
    )

    assert_equal 2, game.hint.possible_instructions.grep(I::Noop).size
  end

  def assert_lists(game, expected)
    assert_equal(
      expected.map { |instruction| describe(instruction) },
      game.hint.possible_instructions.map { |instruction| describe(instruction) }
    )
  end

  def describe(instruction)
    [
      instruction.class,
      *instruction.class.arguments.map { |name| instruction.send(name) }
    ]
  end

  def all_countries(game)
    game.countries.map(&:name)
  end

end
