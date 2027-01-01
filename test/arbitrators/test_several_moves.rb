require "helper"

# Checking several moves at once, before any of them are made. See
# MoveArbitrator#accepts_all?.

class ArbitratorTests::SeveralMovesTest < Struggle::Test

  def test_most_only_accept_one
    game = Game.new
    game.countries.find("Cuba").add_influence(US, 1)
    game.countries.find("Iran").add_influence(US, 1)

    game.engine.add_work_item Arbitrators::Realignment.new(
      player: USSR, ops_counter: OpsCounter.new(2)
    )

    cuba, iran = %w(Cuba Iran).map do |name|
      Instructions::Realignment.new(player: USSR, country_name: name)
    end

    assert_accepts_all game, USSR, cuba
    refute_accepts_all game, USSR, cuba, iran
  end

  def test_total_influence
    game = Game.new
    game.engine.add_work_item Arbitrators::AddInfluence.new(
      player: USSR, influence: USSR, country_names: %w(Poland Hungary),
      total_influence: 3
    )

    assert_accepts_all game, USSR, add_influence(USSR, "Poland", 1),
                                   add_influence(USSR, "Hungary", 2)

    refute_accepts_all game, USSR, add_influence(USSR, "Poland", 2),
                                   add_influence(USSR, "Hungary", 2)
  end

  # Every move has to be allowed by itself as well.
  def test_one_of_them_is_not_allowed
    game = Game.new
    game.engine.add_work_item Arbitrators::AddInfluence.new(
      player: USSR, influence: USSR, country_names: %w(Poland), total_influence: 3
    )

    refute_accepts_all game, USSR, add_influence(USSR, "Poland"),
                                   add_influence(USSR, "Italy")
  end

  # Includes any that were used by an earlier move.
  def test_total_countries
    game = Game.new
    game.engine.add_work_item Arbitrators::AddInfluence.new(
      player: USSR, influence: USSR, country_names: %w(Poland Hungary Romania),
      total_influence: 6, total_countries: 2
    )

    poland, hungary, romania = %w(Poland Hungary Romania).map do |name|
      add_influence(USSR, name)
    end

    assert_accepts_all game, USSR, poland
    assert_accepts_all game, USSR, poland, hungary
    refute_accepts_all game, USSR, poland, hungary, romania

    assert_move_accepted game, USSR, add_influence(USSR, "Romania")

    assert_accepts_all game, USSR, romania, hungary
    refute_accepts_all game, USSR, poland, hungary
  end

  # Influence costs 2 points in Poland, as the USSR controls it.
  def test_price_of_influence
    game = Game.new
    take_control game, USSR, "Poland"
    game.countries.find("Poland").add_influence(US, 1)
    game.countries.find("Italy").add_influence(US, 1)
    take_control game, USSR, "Poland"

    game.engine.add_work_item(
      Instructions::SnapshotCountries.new,
      Arbitrators::AddRestrictedInfluence.new(
        player: US, influence: US, ops_counter: OpsCounter.new(3)
      )
    )

    assert_accepts_all game, US, add_influence(US, "Poland"), add_influence(US, "Italy")
    refute_accepts_all game, US, add_influence(US, "Poland"),
                                 add_influence(US, "Italy", 2)
  end

  # The China Card is worth another point if they are all used in Asia.
  def test_bonus_for_a_region
    game = Game.new
    %w(Poland Pakistan).each { |name| game.countries.find(name).add_influence(USSR, 1) }
    start_action_round game, USSR

    assert_move_accepted game, USSR, play_card(USSR, "TheChinaCard", INFLUENCE)

    assert_accepts_all game, USSR, add_influence(USSR, "Pakistan", 3),
                                   add_influence(USSR, "India", 2)

    refute_accepts_all game, USSR, add_influence(USSR, "Pakistan", 3),
                                   add_influence(USSR, "Poland", 2)
  end

  def test_erasing_influence
    game = Game.new

    erased = %w(Poland Hungary Romania).map do |name|
      game.countries.find(name).add_influence(US, 1)
      remove_influence(US, name)
    end

    game.engine.add_work_item Arbitrators::EraseInfluence.new(
      player: USSR, influence: US, country_names: %w(Poland Hungary Romania),
      total_countries: 2
    )

    assert_accepts_all game, USSR, erased.first
    assert_accepts_all game, USSR, *erased.first(2)
    refute_accepts_all game, USSR, *erased
  end

  def test_doubling_influence
    game = game_with_event("LatinAmericanDebtCrisis")

    doubled = %w(Chile Peru Brazil).map do |name|
      game.countries.find(name).add_influence(USSR, 1)
      add_influence(USSR, name)
    end

    assert_move_accepted game, US, Instructions::Noop.new

    assert_accepts_all game, USSR, *doubled.first(2)
    refute_accepts_all game, USSR, *doubled

    assert_move_accepted game, USSR, doubled.last

    assert_accepts_all game, USSR, doubled.first
    refute_accepts_all game, USSR, *doubled.first(2)
  end

  # The USSR chooses between 1 in South Africa, or 2 in its neighbors. They can't have
  # some of each.
  def test_different_choices
    game = game_with_event("SouthAfricanUnrest")

    south_africa, angola, botswana = ["South Africa", "Angola", "Botswana"].map do |name|
      add_influence(USSR, name)
    end

    assert_accepts_all game, USSR, south_africa
    assert_accepts_all game, USSR, angola, botswana
    refute_accepts_all game, USSR, south_africa, angola

    assert_move_accepted game, USSR, angola

    assert_accepts_all game, USSR, botswana
    refute_accepts_all game, USSR, botswana, angola
  end

  # Passing isn't for any of the choices.
  def test_declining_the_choices
    game = Game.new
    game.countries.find("Nicaragua").add_influence(US, 1)
    play_event game, "OrtegaElectedInNicaragua"
    game.countries.find("Cuba").add_influence(US, 1)

    pass = Instructions::Noop.new
    coup = Instructions::Coup.new(player: USSR, country_name: "Cuba")

    assert_accepts_all game, USSR, pass
    assert_accepts_all game, USSR, coup
    refute_accepts_all game, USSR, pass, coup
  end

  def assert_accepts_all(game, player, *instructions)
    assert accepts_all?(game, player, instructions), "Should be accepted"
  end

  def refute_accepts_all(game, player, *instructions)
    refute accepts_all?(game, player, instructions), "Should be rejected"
  end

  def accepts_all?(game, player, instructions)
    moves = instructions.map do |instruction|
      Move.new(player: player, instruction: instruction)
    end

    game.hint.accepts_all?(moves)
  end

end
