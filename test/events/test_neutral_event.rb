require "helper"

# Neutral events usually belong to the phasing player. Some events let the other
# player play one out of turn, such as when the USSR plays Star Wars.
#
# In these tests, the US plays every event in a USSR action round.

class NeutralEventTest < Struggle::Test

  def test_event_belongs_to_the_player
    play "NuclearTestBan"

    assert_nil @game.hint
    assert_equal 3, @game.victory_track.score
  end

  def test_player_fights_the_war
    play "IndoPakistaniWar", die: OneSidedDie.new(6)

    war = Instructions::IndoPakistaniWar.new(country_name: "India")

    assert_move_rejected @game, USSR, war
    assert_move_accepted @game, US,   war

    assert_equal 2, @game.victory_track.score
    assert_equal 2, @game.military_ops.value(US)
    assert_equal 0, @game.military_ops.value(USSR)
  end

  # The US rolls first, and adds 2 as the sponsor.
  def test_player_sponsors_the_olympic_games
    play "OlympicGames", die: ProgrammedDie.new(3, 4)

    assert_move_rejected @game, US,   Instructions::SupportOlympicGames.new
    assert_move_accepted @game, USSR, Instructions::SupportOlympicGames.new

    assert_equal 2, @game.victory_track.score
  end

  def test_player_gets_the_free_move_from_a_boycott
    play "OlympicGames"

    assert_move_accepted @game, USSR, Instructions::BoycottOlympicGames.new

    assert_move_accepted @game, US, Instructions::FreeMove.new(
      player: US, operation: :influence
    )
  end

  # DEFCON is always the responsibility of the phasing player.
  def test_phasing_player_still_loses_at_defcon_one
    play "OlympicGames", defcon: 2

    assert_move_accepted @game, USSR, Instructions::BoycottOlympicGames.new

    assert_nil @game.hint
    assert_equal US, @game.victory.winner
  end

  # The US gives 6 VP to the USSR, but is still ahead.
  def test_player_decides_the_outcome_of_wargames
    play "Wargames", defcon: 2
    @game.victory_track.award(US, 7)

    end_game = Instructions::WargamesAwardVpAndEndGame.new

    assert_move_rejected @game, USSR, end_game
    assert_move_accepted @game, US,   end_game

    assert_equal 1,  @game.victory_track.score
    assert_equal US, @game.victory.winner
  end

  # An event should say that it's neutral, instead of using the phasing player.
  # Defectors is the exception, as it depends on whose action round it is.
  def test_only_defectors_depends_on_the_phasing_player
    events = Events::CardEvents.constants.map do |name|
      Events::CardEvents.const_get(name)
    end

    dependent = events.select do |event|
      event.needs.include?(:phasing_player) && !(event < Events::NeutralEvent)
    end

    assert_equal [Events::CardEvents::Defectors], dependent
  end

  def play(card_ref, defcon: 5, **args)
    @game = Game.new(**args)
    @game.defcon.set(defcon)
    @game.phasing_player.player = USSR
    @game.engine.add_work_item @game.events.find(card_ref, player: US)
  end

end
