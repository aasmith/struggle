require "helper"

# What each arbitrator asks the player.

class ArbitratorTests::QuestionTest < Struggle::Test

  # Leaves out the ones that only exist for other tests, and the one that the others
  # inherit from.
  def test_every_arbitrator_has_a_question
    arbitrators = ObjectSpace.each_object(Class).select do |type|
      type < MoveArbitrator && type.name&.match?(/\A(Arbitrators|Events)::/)
    end

    missing = arbitrators.select do |type|
      type.instance_method(:question).owner == MoveArbitrator
    end

    assert_operator arbitrators.size, :>, 20
    assert_equal [Arbitrators::ChangeInfluence], missing
  end

  ## Cards

  def test_playing_a_card
    game = Game.new
    start_action_round game, USSR, holding: %w(DuckAndCover)

    assert_asks "Play a card", game

    assert_move_accepted game, USSR, play_card(USSR, "DuckAndCover", EVENT)

    assert_asks "Now use the other half of Duck and Cover", game
  end

  def test_trapped
    {
      %w(DuckAndCover AsiaScoring) => "Discard a card to try to escape",
      %w(AsiaScoring)              => "Play a scoring card",
      %w()                         => "Nothing to escape with"
    }.each do |cards, question|
      game = Game.new
      put_in_effect game, "BearTrap", by: US
      start_action_round game, USSR, holding: cards

      assert_asks question, game
    end
  end

  def test_headline
    assert_asks "Choose a headline", Arbitrators::HeadlineChoice.new(player: US)
  end

  def test_discarding
    game = Game.new
    give_cards game, US, "Fidel", "Nato"
    play_event game, "AskNotWhatYourCountry"

    assert_asks "Discard a card", game

    assert_move_accepted game, US, discard(US, "Fidel")

    assert_asks "Discard another card", game
  end

  def test_discarding_to_prevent_something
    game = Game.new
    give_cards game, US, "Nato"
    play_event game, "Blockade"

    assert_asks "Discard a card worth at least 3 ops", game
  end

  def test_cards_from_the_discards
    game = Game.new
    game.discards << game.cards.find_by_ref("Fidel")
    play_event game, "SaltNegotiations", player: US

    assert_asks "Take a card from the discards", game

    game = Game.new
    game.space_race.advance US
    game.discards << game.cards.find_by_ref("Fidel")
    play_event game, "StarWars"

    assert_asks "Play the event of a card from the discards", game
  end

  def test_cards_from_the_other_hand
    game = Game.new
    give_cards game, US, "Nato"
    play_event game, "AldrichAmesRemix"

    assert_asks "Choose a card for the US to discard", game

    game = Game.new
    give_cards game, USSR, "Fidel"
    play_event game, "GrainSalesToSoviets"

    assert_asks "Play Fidel from the USSR hand", game

    assert_move_accepted game, US, play_card(US, "Fidel", EVENT)

    assert_asks "Now use the other half of Fidel", game
  end

  def test_cards_with_the_other_event
    game = Game.new
    give_cards game, US, "Fidel"
    play_event game, "UnIntervention", player: US

    assert_asks "Use a USSR card without its event", game
  end

  # The USSR has two cards that are worth the same.
  def test_exchange
    game = Game.new
    give_cards game, USSR, "Blockade", "RomanianAbdication"
    play_event game, "MissileEnvy", player: US

    assert_asks "Give a card to the US", game
  end

  ## Influence

  def test_influence
    choices = { player: US, influence: USSR, country_names: %w(Poland),
                total_influence: 3 }

    game = game_with(Arbitrators::AddInfluence.new(**choices))
    game.countries.find("Poland").add_influence(USSR, 3)

    assert_asks "Add influence (3 left)", game

    assert_move_accepted game, US, add_influence(USSR, "Poland")

    assert_asks "Add influence (2 left)", game

    game = game_with(Arbitrators::RemoveInfluence.new(**choices))
    game.countries.find("Poland").add_influence(USSR, 3)

    assert_asks "Remove USSR influence (3 left)", game
  end

  # Otherwise a player only finds out when they try to use more in the same country.
  def test_limits_on_influence
    {
      { limit_per_country: 1 } => "3 left, 1 per country",
      { limit_per_country: 2 } => "3 left, up to 2 per country",
      { total_countries: 1 }   => "3 left, in one country",
      { total_countries: 2 }   => "3 left, in up to 2 countries",

      { limit_per_country: 2, total_countries: 2 } =>
        "3 left, up to 2 per country, in up to 2 countries",

      # There isn't enough influence to go over these.
      { limit_per_country: 3 } => "3 left",
      { total_countries: 3 }   => "3 left"
    }.each do |limits, left|
      choices = { player: US, influence: USSR, country_names: %w(Poland Hungary),
                  total_influence: 3, **limits }

      assert_asks "Add influence (#{left})",
        game_with(Arbitrators::AddInfluence.new(**choices))

      game = game_with(Arbitrators::RemoveInfluence.new(**choices))
      game.countries.find("Poland").add_influence(USSR, 3)

      assert_asks "Remove USSR influence (#{left})", game
    end
  end

  # It still matters for the last one, as it can't go in the same country again.
  def test_limits_stay_until_the_end
    game = Game.new
    play_event game, "Decolonization"

    assert_asks "Add influence (4 left, 1 per country)", game

    %w(Burma Angola Zaire).each do |country_name|
      assert_move_accepted game, USSR, add_influence(USSR, country_name)
    end

    assert_asks "Add influence (1 left, 1 per country)", game
  end

  def test_influence_from_operations
    game = Game.new
    start_action_round game, US, holding: %w(Nato)

    assert_move_accepted game, US, play_card(US, "Nato", INFLUENCE)

    assert_asks "Add influence (4 ops left)", game
  end

  def test_all_of_the_influence_in_a_country
    game = game_with(
      Arbitrators::EraseInfluence.new(
        player: USSR, influence: US, country_names: %w(Poland), total_countries: 2
      )
    )

    game.countries.find("Poland").add_influence(US, 3)

    assert_asks "Remove all US influence from a country (2 left)", game

    game = Game.new
    game.countries.find("Chile").add_influence(USSR, 1)
    game.countries.find("Peru").add_influence(USSR, 1)
    play_event game, "LatinAmericanDebtCrisis"

    assert_move_accepted game, US, Instructions::Noop.new
    assert_asks "Double your influence in a country (2 left)", game

    assert_move_accepted game, USSR, add_influence(USSR, "Chile")
    assert_asks "Double your influence in a country (1 left)", game
  end

  def test_moving_influence
    game = Game.new
    game.countries.find("Poland").add_influence(USSR, 1)
    play_event game, "DeStalinization"

    assert_asks "Move influence (4 left, up to 2 to each country)", game
  end

  ## Anything that rolls the die

  def test_operations_against_the_opponent
    counter = OpsCounter.new(2)

    game = game_with(Arbitrators::Coup.new(player: US, ops_counter: counter))
    game.countries.find("Cuba").add_influence(USSR, 1)

    assert_asks "Attempt a coup (2 ops)", game

    game = game_with(Arbitrators::Realignment.new(player: US, ops_counter: counter))
    game.countries.find("Cuba").add_influence(USSR, 1)

    assert_asks "Roll for realignment (2 left)", game
  end

  def test_war
    assert_asks "Invade a country", game_with_event("BrushWar")
  end

  def test_using_operations_for_something
    assert_asks "Use the operations", game_with_event("CiaCreated")
  end

  ## The rest

  def test_choosing_one_thing
    assert_asks "Choose a region", game_with_event("Chernobyl")
    assert_asks "Choose one",      game_with_event("OlympicGames")
    assert_asks "Set DEFCON",      game_with_event("HowILearnedToStopWorrying")

    assert_asks "Change DEFCON", Arbitrators::AdjustDefcon.new(player: US)
  end

  # Asks about every choice, until the player has made one.
  def test_choosing_between_arbitrators
    game = Game.new
    game.countries.find("Poland").add_influence(US, 1)
    play_event game, "WarsawPactFormed"

    assert_asks "Remove all US influence from a country (4 left), or " \
      "Add influence (5 left, up to 2 per country)", game

    assert_move_accepted game, USSR, add_influence(USSR, "Poland")

    assert_asks "Add influence (4 left, up to 2 per country)", game
  end

  # Junta has a realignment for each region, but that's the same question.
  def test_choices_with_the_same_question
    game = Game.new
    game.countries.find("Cuba").add_influence(USSR, 1)
    play_event game, "Junta", player: US

    assert_move_accepted game, US, add_influence(US, "Haiti", 2)

    assert_asks "Attempt a coup (2 ops), or Roll for realignment (2 left)", game
  end

  # These would be confusing if they were put together, so the events have their own.
  def test_choices_that_are_hard_to_follow
    game = game_with_event("SouthAfricanUnrest")

    assert_asks "Add 1 influence to South Africa, or 2 to its neighbors", game

    assert_move_accepted game, USSR, add_influence(USSR, "Angola")

    assert_asks "Add influence (1 left)", game

    game = Game.new
    %w(Romania Bulgaria).each { |name| game.countries.find(name).add_influence(USSR, 1) }
    play_event game, "IndependentReds"

    assert_asks "Match the influence of the USSR in a country", game
  end

  def game_with(arbitrator)
    Game.new.tap { |game| game.engine.add_work_item arbitrator }
  end

  # Takes a game, or an arbitrator that doesn't need one.
  def assert_asks(question, asking)
    asking = asking.hint if Game === asking

    assert_equal question, asking.question
  end

end
