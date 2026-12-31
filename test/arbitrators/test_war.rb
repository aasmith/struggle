require "helper"

class ArbitratorTests::WarTest < Struggle::Test

  def setup
    @arb = Arbitrators::War.new(
      player: US,
      country_names: %w(a b),
      war_instruction: Events::CardEvents::IranIraqWar::Invasion
    )

    @move = EmptyMove.new(
      player: US,
      instruction: Events::CardEvents::IranIraqWar::Invasion.new(
        country_name: "b"
      )
    )

    # Usually done by the engine.
    @move.fill_in_player
  end

  def test_invalid_player
    @move.player = USSR

    refute @arb.accepts?(@move)
  end

  def test_invalid_instruction
    @move.instruction = Class.new

    refute @arb.accepts?(@move)
  end

  def test_invalid_country
    @move.instruction.country_name = "c"

    refute @arb.accepts?(@move)
  end

  def test_invade
    assert @arb.accepts?(@move)
  end

end
