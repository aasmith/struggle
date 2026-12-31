require "helper"

# See the assumptions about Missile Envy in RULINGS.md.

module CardEventTests
  class MissileEnvyTest < Struggle::Test

    def setup
      # Never rolls low enough to advance in the space race.
      @game = Game.new(die: OneSidedDie.new(6))

      start_turn
    end

    ## The exchange

    def test_takes_the_most_valuable_card_from_the_opponent
      play_missile_envy US, against: %w(DuckAndCover Fidel)

      assert_equal %w(Fidel MissileEnvy), hand(USSR)
      assert_empty hand(US)
    end

    # No matter where it is in their hand.
    def test_takes_the_most_valuable_card
      play_missile_envy US, against: %w(Nasser Fidel Comecon Blockade)

      assert_equal %w(Blockade Fidel MissileEnvy Nasser), hand(USSR).sort
    end

    # Duck and Cover is worth 1 VP at DEFCON 4.
    def test_own_event_happens
      play_missile_envy US, against: %w(DuckAndCover)

      assert_nil @game.hint
      assert_equal 1, @game.victory_track.score
      assert_equal %w(DuckAndCover), discards
    end

    def test_neutral_event_happens
      play_missile_envy US, against: %w(NuclearTestBan)

      assert_nil @game.hint
      assert_equal 3, @game.victory_track.score
    end

    # Comecon would be removed if its event had happened.
    def test_opponents_event_is_used_for_operations_instead
      play_missile_envy US, against: %w(Comecon)

      assert_move_accepted @game, US, Instructions::FreeMove.new(
        player: US, operation: :influence
      )

      assert_move_rejected @game, US, add_influence(US, "Canada", 4)
      assert_move_accepted @game, US, add_influence(US, "Canada", 3)

      assert_nil @game.hint
      assert_influence @game, "Poland"
      assert_equal %w(Comecon), discards
    end

    def test_opponent_chooses_between_cards_of_the_same_value
      play_missile_envy US, against: %w(DuckAndCover Comecon Fidel)

      assert_move_rejected @game, USSR, exchange(USSR, "Fidel")
      assert_move_rejected @game, US,   exchange(USSR, "Comecon")
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, exchange(USSR, "DuckAndCover")

      assert_nil @game.hint
      assert_equal %w(Comecon Fidel MissileEnvy), hand(USSR).sort
    end

    # Containment makes the 3 op card worth 4 as well.
    def test_value_is_modified
      put_in_effect @game, "Containment", by: US

      play_missile_envy USSR, against: %w(Nato DuckAndCover TrumanDoctrine)

      assert_move_rejected @game, US, exchange(US, "TrumanDoctrine")
      assert_move_accepted @game, US, exchange(US, "DuckAndCover")
    end

    # The China Card is worth 4 ops, but is never part of a hand.
    def test_discarded_when_the_opponent_has_no_operations_cards
      play_missile_envy US, against: %w(AsiaScoring)

      assert_nil @game.hint
      assert_equal %w(AsiaScoring), hand(USSR)
      assert_equal %w(MissileEnvy), discards
      assert @game.china_card.playable_by?(USSR)
    end

    # Without an action round, so nothing else would discard it.
    def test_event_discards_the_card_when_there_is_nothing_to_exchange
      game = game_with_event("MissileEnvy")

      assert_nil game.hint
      assert_equal %w(MissileEnvy), game.discards.map(&:ref)
    end

    def test_nothing_happens_when_the_event_is_prevented
      play_missile_envy US, against: %w(Nato)

      assert_nil @game.hint
      refute_includes @game.events_in_effect, "Nato"
      assert_equal %w(Nato), discards
    end

    def test_un_intervention_needs_a_card_to_go_with_it
      play_missile_envy US, against: %w(UnIntervention)

      assert_nil @game.hint
      assert_equal %w(UnIntervention), discards
    end

    def test_un_intervention_uses_a_card_from_the_players_hand
      give_cards @game, US, "Fidel"
      play_missile_envy US, against: %w(UnIntervention)

      assert_move_accepted @game, US, play_card(US, "Fidel", INFLUENCE)
      assert_move_accepted @game, US, add_influence(US, "Canada", 2)

      assert_nil @game.hint
    end

    ## Afterwards

    def test_opponent_has_to_use_it_for_operations_in_the_next_round
      play_missile_envy US, against: %w(DuckAndCover Fidel)
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", EVENT)
      assert_move_rejected @game, USSR, play_card(USSR, "TheChinaCard", SPACE)
      assert_move_rejected @game, USSR, play_card(USSR, "MissileEnvy", EVENT)
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, play_card(USSR, "MissileEnvy", INFLUENCE)
      assert_move_accepted @game, USSR, add_influence(USSR, "Finland", 2)

      assert_nil @game.hint
      assert_includes discards, "MissileEnvy"
      refute_includes @game.events_in_effect, "MissileEnvy"

      assert_can_play_freely USSR, "Fidel"
    end

    # If the USSR plays it as a headline, then it has the first action round. The US
    # still has to use it in the round after that.
    def test_still_has_to_be_used_after_the_other_player_has_a_round
      play_missile_envy USSR, against: %w(NuclearTestBan Fidel)

      assert_can_play_freely USSR, "Nasser", holding: "Nasser"

      start_action_round @game, US

      assert_move_rejected @game, US, play_card(US, "Fidel", INFLUENCE)
      assert_move_accepted @game, US, play_card(US, "MissileEnvy", INFLUENCE)
    end

    def test_opponent_can_use_it_for_the_space_race
      play_missile_envy US, against: %w(DuckAndCover)
      start_action_round @game, USSR

      assert_move_accepted @game, USSR, play_card(USSR, "MissileEnvy", SPACE)
    end

    def test_opponent_cannot_headline_it
      play_missile_envy US, against: %w(DuckAndCover Fidel)

      @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

      assert_move_rejected @game, USSR, headline(USSR, "MissileEnvy")
      assert_move_accepted @game, USSR, headline(USSR, "Fidel")
    end

    # The USSR could lose it to Terrorism, and then the US is dealt it next turn.
    def test_other_player_can_headline_it_if_they_get_it
      play_missile_envy US, against: %w(DuckAndCover)

      @game.hands.remove(USSR, missile_envy)
      @game.hands.add(US, missile_envy)

      @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: US)

      assert_move_accepted @game, US, headline(US, "MissileEnvy")
    end

    def test_can_be_headlined_when_it_was_not_exchanged
      give_cards @game, USSR, "MissileEnvy"

      @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

      assert_move_accepted @game, USSR, headline(USSR, "MissileEnvy")
    end

    # Doesn't matter if they get it back later.
    def test_opponent_is_free_once_it_has_left_their_hand
      play_missile_envy US, against: %w(DuckAndCover Fidel Nasser)

      @game.hands.remove(USSR, missile_envy)
      assert_can_play_freely USSR, "Fidel"

      @game.hands.add(USSR, missile_envy)
      assert_can_play_freely USSR, "Nasser"
    end

    # The US is waiting to use Missile Envy in its own action round, but this one
    # belongs to the USSR.
    def test_does_not_affect_a_card_played_out_of_turn
      play_missile_envy USSR, against: %w(Comecon)

      start_action_round @game, USSR,
        holding: %w(GrainSalesToSoviets PanamaCanalReturned)

      assert_move_accepted @game, USSR,
        play_card(USSR, "GrainSalesToSoviets", EVENT)

      assert_move_accepted @game, US,
        play_card(US, "PanamaCanalReturned", EVENT)
    end

    ## Trapped by Bear Trap or Quagmire, see Ruling #11

    # The die always rolls a 6, so the USSR never escapes by itself.

    def test_trapped_opponent_has_to_discard_it
      trap_ussr_with_missile_envy holding: %w(Fidel)

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "Fidel")
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, discard(USSR, "MissileEnvy")
      assert_nil @game.hint

      # Has a free choice after that.
      start_action_round @game, USSR

      assert_move_accepted @game, USSR, discard(USSR, "Fidel")
    end

    # Red Scare/Purge makes it worth 1, which is too low. Comecon is still worth 2.
    def test_trapped_opponent_can_discard_another_card_if_its_value_is_too_low
      put_in_effect @game, "RedScarePurge", by: US
      trap_ussr_with_missile_envy holding: %w(Comecon Fidel)

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "MissileEnvy")
      assert_move_accepted @game, USSR, discard(USSR, "Comecon")
      assert_nil @game.hint

      # Has to use it as soon as possible, which is in the next turn.
      @game.events_this_turn.clear
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "Fidel")
      assert_move_accepted @game, USSR, discard(USSR, "MissileEnvy")
    end

    def test_opponent_has_to_use_it_for_operations_after_escaping
      put_in_effect @game, "RedScarePurge", by: US
      trap_ussr_with_missile_envy holding: %w(Comecon Fidel)

      start_action_round @game, USSR
      assert_move_accepted @game, USSR, discard(USSR, "Comecon")

      @game.events_in_effect.remove "BearTrap"
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_accepted @game, USSR, play_card(USSR, "MissileEnvy", INFLUENCE)
    end

    # See rule 10.1.5.
    def test_trapped_opponent_can_play_a_scoring_card_in_the_last_round
      trap_ussr_with_missile_envy holding: %w(Fidel AsiaScoring)

      start_turn round: 6
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "Fidel")
      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
      assert_nil @game.hint

      # Still has to be used in the round after that.
      start_turn
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "Fidel")
      assert_move_accepted @game, USSR, discard(USSR, "MissileEnvy")
    end

    def test_trapped_opponent_cannot_headline_it
      trap_ussr_with_missile_envy holding: %w(Fidel)

      @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

      assert_move_rejected @game, USSR, headline(USSR, "MissileEnvy")
      assert_move_accepted @game, USSR, headline(USSR, "Fidel")
    end

    # The US takes NATO, which does nothing.
    def trap_ussr_with_missile_envy(holding:)
      put_in_effect @game, "BearTrap", by: US
      play_missile_envy US, against: ["Nato", *holding]

      assert_nil @game.hint
    end

    ## Holding a scoring card, see rule 10.1.5

    def test_scoring_card_can_be_played_instead_in_the_last_round
      play_missile_envy US, against: %w(DuckAndCover Fidel AsiaScoring)

      start_turn round: 6
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
      assert_nil @game.hint

      # Still has to be used in the round after that.
      start_turn
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_accepted @game, USSR, play_card(USSR, "MissileEnvy", INFLUENCE)
    end

    def test_scoring_card_has_to_wait_if_there_is_another_round
      play_missile_envy US, against: %w(DuckAndCover AsiaScoring)

      start_turn round: 5
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    def test_scoring_card_can_be_played_if_every_round_is_needed_for_them
      play_missile_envy US, against: %w(DuckAndCover AsiaScoring EuropeScoring)

      start_turn round: 5
      start_action_round @game, USSR

      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    # The USSR will lose for holding the other one, but can still play the first.
    def test_scoring_card_can_be_played_if_there_are_more_than_enough
      play_missile_envy US, against: %w(DuckAndCover AsiaScoring EuropeScoring)

      start_turn round: 6
      start_action_round @game, USSR

      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    def test_scoring_card_can_wait_for_an_extra_round
      play_missile_envy US, against: %w(DuckAndCover AsiaScoring)

      start_turn round: 6
      8.times { @game.space_race.advance(USSR) }
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    def test_opponent_can_pass_an_extra_round_but_not_play_another_card
      play_missile_envy US, against: %w(DuckAndCover Fidel)

      start_turn round: 7
      8.times { @game.space_race.advance(USSR) }

      @game.engine.add_work_item(
        Instructions::OptionalActionRound.new(player: USSR)
      )

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_accepted @game, USSR, Instructions::Noop.new

      # Still has to be used in the round after that.
      start_turn
      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
    end

    # Plays the event in an action round, where the opponent holds these cards.
    def play_missile_envy(player, against:)
      give_cards @game, player.opponent, *against

      start_action_round @game, player, holding: %w(MissileEnvy)

      assert_move_accepted @game, player,
        play_card(player, "MissileEnvy", EVENT)
    end

    def assert_can_play_freely(player, card_ref, holding: [])
      start_action_round @game, player, holding: [*holding]

      assert_move_accepted @game, player, play_card(player, card_ref, INFLUENCE)

      while Arbitrators::AddRestrictedInfluence === @game.hint
        assert_move_accepted @game, player, add_influence(player, "Finland")
      end

      assert_nil @game.hint
    end

    # Begins a turn that has six action rounds, at the given one.
    def start_turn(round: 1)
      @game.action_round.start
      @game.action_round.total = 6

      (round - 1).times { @game.action_round.advance }
    end

    def exchange(player, card_ref)
      Events::CardEvents::MissileEnvy::ExchangeCard.new(
        player: player, card_ref: card_ref
      )
    end

    def headline(player, card_ref)
      Instructions::ChooseHeadline.new(player: player, card_ref: card_ref)
    end

    def missile_envy
      @game.cards.find_by_ref("MissileEnvy")
    end

    def hand(player)
      @game.hand(player).map(&:ref)
    end

    def discards
      @game.discards.map(&:ref)
    end

  end
end
