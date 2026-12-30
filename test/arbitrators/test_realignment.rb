require "helper"

class ArbitratorTests::RealignmentTest < Struggle::Test

  def setup
    @arb = Arbitrators::Realignment.new(
      player: US,
      ops_counter: SimpleOpsCounter.new(1)
    )

    @arb.country_protections = CountryProtections.new(EventsInEffect.new)

    @move = EmptyMove.new(
      player: US,
      instruction: Instructions::Realignment.new(
        player: US,
        country_name: :notimportant
      )
    )
  end

  def test_cannot_realign_without_opponent_presence
    country = FakeCountry.new(ussr: 0, us: 1)

    @arb.countries = FakeCountries.new(country)
    @arb.defcon    = BlanketDefcon.new(prevents_everything: false)

    refute @arb.accepts?(@move)
  end

  def test_cannot_realign_in_defcon_restricted_regions
    country = FakeCountry.new(ussr: 1, us: 1)

    @arb.countries = FakeCountries.new(country)
    @arb.defcon    = BlanketDefcon.new(prevents_everything: true)

    refute @arb.accepts?(@move)
  end

  def test_invalid_player
    @move.instruction.player = USSR

    refute @arb.accepts?(@move)
  end

  def test_invalid_instruction
    @move.instruction = Instructions::Noop.new

    refute @arb.accepts?(@move)
  end

  def test_invalid_country
    @arb.countries = FakeCountries.new
    @arb.country_names = %w(aaa bbb)
    @move.instruction.country_name = "ccc"

    refute @arb.accepts?(@move)
  end

  def test_valid_country
    country = FakeCountry.new(ussr: 1, us: 1)

    @arb.country_names = %w(aaa bbb ccc)
    @move.instruction.country_name = "ccc"

    @arb.countries = FakeCountries.new(country)
    @arb.defcon    = BlanketDefcon.new(prevents_everything: false)

    assert @arb.accepts?(@move)
    @arb.accept @move
    assert @arb.complete?
  end

  def test_accepts_realign_with_opponent_influence_and_permissive_defcon
    country = FakeCountry.new(ussr: 1, us: 1)

    @arb.countries = FakeCountries.new(country)
    @arb.defcon    = BlanketDefcon.new(prevents_everything: false)

    assert @arb.accepts?(@move)
    @arb.accept @move
    assert @arb.complete?
  end

  def test_multiple_realignments_are_counted
    country = FakeCountry.new(ussr: 4, us: 4)

    @arb.countries   = FakeCountries.new(country)
    @arb.defcon      = BlanketDefcon.new(prevents_everything: false)
    @arb.ops_counter = SimpleOpsCounter.new(2)

    assert @arb.accepts?(@move)
    @arb.accept @move
    refute @arb.complete?, "Should be one more realignment allowed"

    assert @arb.accepts?(@move)
    @arb.accept @move
    assert @arb.complete?, "OpsCounter permitted two realignments"
  end

  def test_complete_when_no_opponent_influence_remains
    countries = Countries.new(generate_countries("Aaa", "Bbb"))
    countries.find("Aaa").add_influence(USSR, 1)

    @arb.countries = countries
    @arb.defcon    = BlanketDefcon.new(prevents_everything: false)

    refute @arb.complete?

    countries.find("Aaa").remove_influence(USSR, 1)

    assert @arb.complete?
  end

  def test_complete_when_defcon_restricts_everywhere
    countries = Countries.new(generate_countries("Aaa"))
    countries.find("Aaa").add_influence(USSR, 1)

    @arb.countries = countries
    @arb.defcon    = BlanketDefcon.new(prevents_everything: true)

    assert @arb.complete?
  end

  def test_complete_when_only_other_countries_can_be_realigned
    countries = Countries.new(generate_countries("Aaa", "Bbb"))
    countries.find("Aaa").add_influence(USSR, 1)

    @arb.countries     = countries
    @arb.country_names = %w(Bbb)
    @arb.defcon        = BlanketDefcon.new(prevents_everything: false)

    assert @arb.complete?
  end

  def test_card_play_finishes_when_there_is_nowhere_left_to_realign
    game = Game.new(die: ProgrammedDie.new(6, 1))
    game.countries.find("Honduras").add_influence(US, 1)

    # Has 2 ops, only one is needed.
    game.engine.add_work_item Instructions::PlayCard.new(
      player: USSR, card_ref: "Decolonization", card_action: :realignment
    )

    assert_move_accepted game, USSR, Instructions::Realignment.new(
      player: USSR, country_name: "Honduras"
    )

    assert_nil game.hint, "The US has no influence left"
  end

  class FakeCountry
    def initialize(ussr:, us:)
      @p = { US => us, USSR => ussr }
    end

    def name
      "Fake"
    end

    def presence?(player)
      @p.fetch(player) > 0
    end
  end

  class FakeOpsCounter
    def value_for_country(*)
      rand(6) + 1
    end
  end

end
