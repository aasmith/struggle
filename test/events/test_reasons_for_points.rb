require "helper"

# Some events work out how many points to give, or only give them in a certain case. The
# log says how, as "US is awarded 2 Victory Points" doesn't help the other player much.

class ReasonsForPointsTest < Struggle::Test

  def setup
    @game = Game.new
  end

  def test_alliance_for_progress
    take_control @game, US, "Mexico"
    take_control @game, US, "Chile"

    # Not a battleground, and not in the Americas.
    take_control @game, US, "Peru"
    take_control @game, US, "Italy"

    assert_reason "AllianceForProgress",
      "US gets 1 Victory Point for control of Mexico",
      "US gets 1 Victory Point for control of Chile",
      "US is awarded 2 Victory Points."
  end

  def test_opec
    take_control @game, USSR, "Libya"

    assert_reason "Opec",
      "USSR gets 1 Victory Point for control of Libya",
      "USSR is awarded 1 Victory Point."
  end

  def test_no_countries
    assert_reason "AllianceForProgress",
      "The US doesn't control any battlegrounds in Central or South America."

    assert_reason "Opec", "The USSR doesn't control any of the OPEC countries."
  end

  def test_arms_race
    @game.military_ops.increment(USSR, 1)

    assert_reason "ArmsRace",
      "The US doesn't have more military ops than the USSR (0 to 1).", player: US

    @game.military_ops.increment(US, 2)

    assert_reason "ArmsRace",
      "The US has more military ops than the USSR (2 to 1), but not the 5 that DEFCON " \
        "requires.",
      "US is awarded 1 Victory Point.", player: US

    @game.defcon.set(2)

    assert_reason "ArmsRace",
      "The US has more military ops than the USSR (2 to 1), and the 2 that DEFCON " \
        "requires.",
      "US is awarded 3 Victory Points.", player: US
  end

  def test_kitchen_debates
    take_control @game, USSR, "Cuba"

    assert_reason "KitchenDebates",
      "The US doesn't control more battlegrounds than the USSR (0 to 1)."

    take_control @game, US, "Mexico"
    take_control @game, US, "Chile"

    assert_reason "KitchenDebates",
      "The US controls more battlegrounds than the USSR (2 to 1).",
      "US is awarded 2 Victory Points."
  end

  def test_reagan_bombs_libya
    @game.countries.find("Libya").add_influence(USSR, 5)

    assert_reason "ReaganBombsLibya",
      "The USSR has 5 influence in Libya, and every 2 are worth a Victory Point.",
      "US is awarded 2 Victory Points."
  end

  # The award is from before DEFCON improves.
  def test_nuclear_test_ban
    @game.defcon.set(4)

    assert_reason "NuclearTestBan",
      "The award is DEFCON minus 2, and DEFCON is 4.",
      "US is awarded 2 Victory Points.",
      "DEFCON goes from 4 to 5.", player: US
  end

  # The award is from after DEFCON degrades.
  def test_duck_and_cover
    @game.defcon.set(4)

    assert_reason "DuckAndCover",
      "DEFCON goes from 4 to 3.",
      "The award is 5 minus DEFCON, and DEFCON is 3.",
      "US is awarded 2 Victory Points."
  end

  def test_already_has_the_china_card
    assert_reason "CulturalRevolution",
      "The USSR already has The China Card.", "USSR is awarded 1 Victory Point."

    @game.china_card.transfer US

    assert_reason "NixonPlaysTheChinaCard",
      "The US already has The China Card.", "US is awarded 2 Victory Points."
  end

  # Checks everything that the log says about the event, apart from what happens to the card
  # afterwards.
  def assert_reason(card_ref, *lines, **args)
    said = lines_from(@game) do
      play_event @game, card_ref, **args
      @game.hint
    end

    assert_equal lines, said.map(&:strip).grep_v(/\AAdding card/), card_ref
  end

end
