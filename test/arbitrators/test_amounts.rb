require "helper"
require "timeout"

# Everything that takes an amount from a player's move. It has to be a whole number,
# and anything else is a rejected move. Otherwise a country could be left with half an
# influence, or the game with a DEFCON that doesn't exist.

class ArbitratorTests::AmountsTest < Struggle::Test

  # In each test, 1 is the right amount.
  BAD_AMOUNTS = [
    0, -1, 0.5, 1.0, 1.5, Float::INFINITY, Float::NAN, "1", :one, nil
  ]

  def test_adding_influence_with_operations
    start_placing_influence

    assert_only_accepts_one(USSR) { |n| add_influence(USSR, "Finland", n) }
  end

  def test_adding_influence_because_of_an_event
    @game = game_with_event("OasFounded")

    assert_only_accepts_one(US) { |n| add_influence(US, "Cuba", n) }
  end

  def test_removing_influence
    @game = game_with_event("TheVoiceOfAmerica")
    influence "Cuba", USSR

    assert_only_accepts_one(US) { |n| remove_influence(USSR, "Cuba", n) }
  end

  def test_removing_all_of_the_influence_from_a_country
    @game = game_with_event("TrumanDoctrine")
    influence "Finland", USSR

    assert_only_accepts_one(US) { |n| remove_influence(USSR, "Finland", n) }
  end

  def test_doubling_the_influence_in_a_country
    @game = game_with_event("LatinAmericanDebtCrisis")
    influence "Chile", USSR

    assert_move_accepted @game, US, Instructions::Noop.new

    assert_only_accepts_one(USSR) { |n| add_influence(USSR, "Chile", n) }
  end

  def test_relocating_influence
    @game = game_with_event("DeStalinization")
    influence "Cuba", USSR

    assert_only_accepts_one USSR do |n|
      Instructions::RelocateInfluence.new(
        influence: USSR, amount: n, from: "Cuba", to: "Panama"
      )
    end
  end

  def test_improving_defcon
    @game = Game.new
    @game.defcon.set(3)
    @game.engine.add_work_item Arbitrators::AdjustDefcon.new(player: US)

    assert_only_accepts_one(US) { |n| Instructions::ImproveDefcon.new(amount: n) }
  end

  def test_setting_defcon
    @game = game_with_event("HowILearnedToStopWorrying")

    assert_move_rejected @game, USSR, Instructions::SetDefcon.new(amount: 6)

    assert_only_accepts_one(USSR) { |n| Instructions::SetDefcon.new(amount: n) }
  end

  # The price of each marker depends on the ones before it, so working out the total
  # would take far too long.
  def test_huge_amount_is_rejected_right_away
    start_placing_influence

    Timeout.timeout(5) do
      assert_move_rejected @game, USSR, add_influence(USSR, "Finland", 10**12)
    end
  end

  # The game should still be waiting after every rejected move.
  def assert_only_accepts_one(player)
    BAD_AMOUNTS.each do |amount|
      assert_move_rejected @game, player, yield(amount)
    end

    assert_move_accepted @game, player, yield(1)
  end

  def start_placing_influence
    @game = Game.new
    start_action_round @game, USSR, holding: %w(Comecon)

    assert_move_accepted @game, USSR, play_card(USSR, "Comecon", INFLUENCE)
  end

  def influence(country_name, player)
    @game.countries.find(country_name).add_influence(player, 1)
  end

end
