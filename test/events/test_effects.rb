require "helper"

# What the log says about the lasting effects of each event. Anyone who reads it should know
# what has changed, without having to look at the card.

class EffectsTest < Struggle::Test

  EFFECTS = {
    # This turn
    "AldrichAmesRemix" => "The US hand is revealed for the rest of the turn.",
    "BrezhnevDoctrine" => "USSR cards are worth 1 more op this turn, up to 4.",
    "Chernobyl" => "The USSR can't use ops to add influence in Europe this turn.",
    "Containment" => "US cards are worth 1 more op this turn, up to 4.",
    "CubanMissileCrisis" => "The USSR loses the game if it attempts a coup this turn, " \
      "unless it removes 2 influence from Cuba first.",
    "IranContraScandal" => "The US subtracts 1 from its realignment rolls this turn.",
    "LatinAmericanDeathSquads" => "In Central and South America this turn, the US adds 1 " \
      "to its coup rolls, and the USSR subtracts 1.",
    "NuclearSubs" => "US coups in battlegrounds don't affect DEFCON this turn.",
    "RedScarePurge" => "USSR cards are worth 1 less op this turn, but at least 1.",
    "SaltNegotiations" => "Both players subtract 1 from their coup rolls this turn.",
    "U2Incident" => "The USSR gets another point if UN Intervention is played for the " \
      "event this turn.",
    "VietnamRevolts" => "USSR cards are worth 1 more op this turn, if all of it is used " \
      "in Southeast Asia.",

    # Until something happens
    "BearTrap" => "The USSR is trapped. In each action round it has to discard a card " \
      "worth 2 or more ops, and roll 1 to 4 to escape.",
    "Quagmire" => "The US is trapped. In each action round it has to discard a card " \
      "worth 2 or more ops, and roll 1 to 4 to escape.",
    "FormosanResolution" => "Taiwan is scored as a battleground while the US controls it, " \
      "until the US plays The China Card.",
    "MissileEnvy" => "The USSR has to use Missile Envy for ops in its next action round.",
    "ShuttleDiplomacy" => "The next time that the Middle East or Asia is scored, the USSR " \
      "has one battleground less.",
    "WeWillBuryYou" => "The USSR gets 3 points in the next US action round, unless the US " \
      "plays UN Intervention for the event.",

    # For the rest of the game
    "AnEvilEmpire" => "Flower Power can't be played for the event any more.",
    "CampDavidAccords" => "Arab-Israeli War can't be played for the event any more.",
    "DeGaulleLeadsFrance" => "NATO doesn't protect France.",
    "FlowerPower" => "The USSR gets 2 points whenever the US plays a war card, unless " \
      "it's for the space race.",
    "IranianHostageCrisis" => "Terrorism makes the US discard 2 cards instead of 1.",
    "JohnPaulIiElectedPope" => "Solidarity can now be played for the event.",
    "MarshallPlan" => "NATO can now be played for the event.",
    "WarsawPactFormed" => "NATO can now be played for the event.",
    "Nato" => "The USSR can't attempt a coup or realignment in any country in Europe that " \
      "the US controls.",
    "TearDownThisWall" => "Willy Brandt can't be played for the event any more.",
    "TheIronLady" => "Socialist Governments can't be played for the event any more.",
    "TheReformer" => "The USSR can't attempt a coup in Europe any more.",
    "UsJapanMutualDefensePact" => "The USSR can't attempt a coup or realignment in Japan.",
    "WillyBrandt" => "NATO doesn't protect West Germany."
  }

  EFFECTS.each do |card_ref, effect|
    define_method "test_#{card_ref}" do
      game  = Game.new
      lines = lines_about(game, card_ref)

      assert_equal [effect], lines
      assert_includes in_effect(game), card_ref
    end
  end

  # Both of these happen, but for a different length of time.
  def test_north_sea_oil
    assert_equal [
      "OPEC can't be played for the event any more.",
      "The US has an 8th action round this turn."
    ], lines_about(Game.new, "NorthSeaOil")
  end

  # Otherwise the log would say that something was in effect, but not what it does.
  def test_every_lasting_effect_is_here
    path = File.expand_path("../../lib/struggle/events/card_events/*.rb", __dir__)

    cards = Dir.glob(path).flat_map do |file|
      File.read(file).scan(/PlaceInEffect(?:ThisTurn)?\.new\(\s*card_ref: "(\w+)"/).flatten
    end

    assert_equal cards.uniq.sort, [*EFFECTS.keys, "NorthSeaOil"].sort
  end

  # It's the other way around when the other player uses one of these.
  def test_effects_that_depend_on_who_plays_the_card
    {
      "CubanMissileCrisis" => "The US loses the game if it attempts a coup this turn, " \
        "unless it removes 2 influence from West Germany or Turkey first.",
      "RedScarePurge" => "US cards are worth 1 less op this turn, but at least 1.",
      "LatinAmericanDeathSquads" => "In Central and South America this turn, the USSR " \
        "adds 1 to its coup rolls, and the US subtracts 1.",
      "MissileEnvy" => "The US has to use Missile Envy for ops in its next action round."
    }.each do |card_ref, effect|
      assert_equal [effect], lines_about(Game.new, card_ref, player: USSR)
    end
  end

  # Star Wars could still lead to UN Intervention, so this stays in effect for a bit longer.
  # That's nothing new, so there's no need to say it again.
  def test_only_says_it_once
    game = Game.new
    game.space_race.advance US
    game.discards << game.cards.find_by_ref("Fidel")
    put_in_effect game, "WeWillBuryYou", by: USSR
    start_action_round game, US, holding: %w(StarWars)

    lines = lines_from(game) do
      assert_move_accepted game, US, play_card(US, "StarWars", EVENT)
    end

    assert_includes in_effect(game), "WeWillBuryYou"
    assert_empty lines.grep(/We Will Bury You/)
  end

  ## When an effect ends

  def test_cancelled_by_another_event
    { "FlowerPower" => "AnEvilEmpire", "WillyBrandt" => "TearDownThisWall" }.
      each do |cancelled, card_ref|
        game = Game.new
        put_in_effect game, cancelled, by: USSR

        name = game.cards.find_by_ref(cancelled).name

        assert_includes play(game, card_ref), "#{name} is no longer in effect."
        refute_includes in_effect(game), cancelled

        # There's nothing to say if it wasn't in effect.
        refute_includes play(Game.new, card_ref), "#{name} is no longer in effect."
      end
  end

  def test_removing_the_missiles
    game = Game.new
    game.countries.find("Cuba").add_influence(USSR, 3)
    put_in_effect game, "CubanMissileCrisis", by: US
    start_action_round game, USSR, holding: %w(Fidel)
    game.hint

    lines = lines_from(game) { game.accept game.legal_moves.last }

    assert_includes lines, "USSR removes missiles from Cuba."
    assert_includes lines, "Cuban Missile Crisis is no longer in effect."
  end

  # What the log says after the name of the card, when it's played for the event.
  def lines_about(game, card_ref, player: US)
    name = game.cards.find_by_ref(card_ref).name

    play(game, card_ref, player: player).grep(/\A#{Regexp.escape(name)}: /).
      map { |line| line.delete_prefix("#{name}: ") }
  end

  # Plays an event, along with any choices that it leads to. Any of them will do.
  def play(game, card_ref, player: US)
    card = game.cards.find_by_ref(card_ref)

    give_cards game, player.opponent, "DuckAndCover"
    game.phasing_player.player = card.side || player

    lines_from(game) do
      play_event game, card_ref, **(card.side ? {} : { player: player })

      while game.hint && !in_effect(game).include?(card_ref)
        game.accept game.legal_moves.first
      end
    end
  end

  def in_effect(game)
    [
      *game.events_in_effect, *game.events_this_turn.affecting(US),
      *game.events_this_turn.affecting(USSR)
    ]
  end

end
