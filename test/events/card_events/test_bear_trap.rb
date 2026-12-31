require "helper"

# Quagmire is the same event, but for the other player. See the assumptions about
# both of them in RULINGS.md.

module CardEventTests
  class BearTrapTest < Struggle::Test

    ESCAPES = 4
    FAILS   = 5

    def test_ussr_has_to_discard_a_card_worth_two_ops
      trap_ussr rolls: [ESCAPES], holding: %w(Fidel Nasser)

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", EVENT)
      assert_move_rejected @game, USSR, play_card(USSR, "TheChinaCard", COUP)
      assert_move_rejected @game, USSR, discard(USSR, "TheChinaCard")
      assert_move_rejected @game, USSR, discard(USSR, "Nasser")
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, discard(USSR, "Fidel")

      assert_nil @game.hint, "The action round should be over"

      assert_influence @game, "Cuba"
      assert_equal %w(Fidel),  @game.discards.map(&:ref)
      assert_equal %w(Nasser), @game.hand(USSR).map(&:ref)
    end

    def test_us_cannot_move_for_the_ussr
      trap_ussr holding: %w(Fidel)
      start_action_round @game, USSR

      assert_move_rejected @game, US, discard(USSR, "Fidel")
      assert_move_rejected @game, US, discard(US, "Fidel")

      # The USSR has nothing left, so can only pass.
      @game.hands.clear(USSR)

      assert_move_rejected @game, US,   Instructions::Noop.new
      assert_move_accepted @game, USSR, Instructions::Noop.new
    end

    def test_ussr_escapes_by_rolling_four_or_less
      trap_ussr rolls: [ESCAPES], holding: %w(Fidel Comecon)

      discard_in_action_round "Fidel"
      refute_includes @game.events_in_effect, "BearTrap"

      start_action_round @game, USSR
      assert_move_accepted @game, USSR, play_card(USSR, "Comecon", INFLUENCE)
    end

    def test_ussr_has_to_try_again_after_rolling_more_than_four
      trap_ussr rolls: [FAILS, ESCAPES], holding: %w(Fidel Comecon)

      discard_in_action_round "Fidel"
      assert_includes @game.events_in_effect, "BearTrap"

      start_action_round @game, USSR
      assert_move_rejected @game, USSR, play_card(USSR, "Comecon", INFLUENCE)
      assert_move_accepted @game, USSR, discard(USSR, "Comecon")

      refute_includes @game.events_in_effect, "BearTrap"
    end

    def test_starts_in_the_next_round_when_the_ussr_plays_the_card
      @game = Game.new
      start_action_round @game, USSR, holding: %w(BearTrap Fidel)

      assert_move_accepted @game, USSR, play_card(USSR, "BearTrap", EVENT)
      assert_move_accepted @game, USSR, play_card(USSR, "BearTrap", INFLUENCE)
      assert_move_accepted @game, USSR, add_influence(USSR, "Finland", 3)
      assert_nil @game.hint

      start_action_round @game, USSR
      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
    end

    def test_us_is_not_trapped
      trap_ussr holding: %w(Fidel)
      start_action_round @game, US, holding: %w(DuckAndCover)

      assert_move_accepted @game, US, play_card(US, "DuckAndCover", INFLUENCE)
    end

    def test_does_not_apply_to_headlines
      trap_ussr holding: %w(Nasser)

      @game.engine.add_work_item Arbitrators::HeadlineChoice.new(player: USSR)

      assert_move_accepted @game, USSR, Instructions::ChooseHeadline.new(
        player: USSR, card_ref: "Nasser"
      )
    end

    ## Which cards are worth enough?

    def test_red_scare_can_make_a_card_too_small
      trap_ussr rolls: [ESCAPES], holding: %w(Fidel Comecon)
      put_in_effect @game, "RedScarePurge", by: US

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, discard(USSR, "Fidel")
      assert_move_accepted @game, USSR, discard(USSR, "Comecon")
    end

    def test_brezhnev_doctrine_can_make_a_card_big_enough
      trap_ussr rolls: [ESCAPES], holding: %w(Nasser)
      put_in_effect @game, "BrezhnevDoctrine", by: USSR

      start_action_round @game, USSR

      assert_move_accepted @game, USSR, discard(USSR, "Nasser")
    end

    ## Out of cards. The die has no rolls, so using it would be an error.

    def test_ussr_passes_when_out_of_cards
      trap_ussr holding: %w(Nasser)

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Nasser", INFLUENCE)
      assert_move_rejected @game, USSR, play_card(USSR, "TheChinaCard", COUP)
      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint
      assert_includes @game.events_in_effect, "BearTrap"
    end

    # See Pending Rulings.
    def test_ussr_has_to_play_a_scoring_card_when_out_of_cards
      trap_ussr holding: %w(Nasser AsiaScoring)

      start_action_round @game, USSR

      assert_move_rejected @game, USSR, play_card(USSR, "Nasser", EVENT)
      assert_move_rejected @game, USSR, Instructions::Noop.new
      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)

      assert_nil @game.hint
      assert_includes @game.events_in_effect, "BearTrap"
    end

    # Such as Missile Envy, which is worth 2 ops.
    def test_ussr_can_try_again_after_gaining_another_card
      trap_ussr rolls: [ESCAPES], holding: %w(Nasser)

      start_action_round @game, USSR
      assert_move_accepted @game, USSR, Instructions::Noop.new
      assert_nil @game.hint

      give_cards @game, USSR, "MissileEnvy"
      discard_in_action_round "MissileEnvy"

      refute_includes @game.events_in_effect, "BearTrap"
    end

    ## Holding a scoring card, see rule 10.1.5

    def test_scoring_card_can_be_played_instead_in_the_last_round
      trap_ussr holding: %w(Fidel AsiaScoring)
      start_final_rounds 1

      start_action_round @game, USSR
      assert_move_rejected @game, USSR, play_card(USSR, "AsiaScoring", INFLUENCE)
      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)

      assert_nil @game.hint
      assert_includes @game.events_in_effect, "BearTrap"
    end

    # The USSR is going to lose for holding the other one, but can still score this one.
    def test_scoring_card_can_be_played_when_there_are_too_many_to_play
      trap_ussr holding: %w(Fidel AsiaScoring EuropeScoring)
      start_final_rounds 1

      start_action_round @game, USSR
      assert_move_accepted @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
    end

    def test_scoring_card_has_to_wait_if_there_is_another_round
      trap_ussr rolls: [ESCAPES], holding: %w(Fidel AsiaScoring)
      start_final_rounds 2

      start_action_round @game, USSR
      assert_move_rejected @game, USSR, play_card(USSR, "AsiaScoring", EVENT)
      assert_move_accepted @game, USSR, discard(USSR, "Fidel")
    end

    ## Extra action rounds

    def test_extra_round_can_be_used_to_escape
      trap_ussr rolls: [ESCAPES], holding: %w(Fidel)
      start_extra_round

      assert_move_rejected @game, USSR, play_card(USSR, "Fidel", INFLUENCE)
      assert_move_accepted @game, USSR, discard(USSR, "Fidel")

      refute_includes @game.events_in_effect, "BearTrap"
    end

    def test_extra_round_can_be_passed
      trap_ussr holding: %w(Fidel)
      start_extra_round

      assert_move_accepted @game, USSR, Instructions::Noop.new

      assert_nil @game.hint
      assert_includes @game.events_in_effect, "BearTrap"
    end

    def trap_ussr(holding:, rolls: [])
      @game = Game.new(die: ProgrammedDie.new(*rolls))

      put_in_effect @game, "BearTrap", by: US
      give_cards @game, USSR, *holding
    end

    def discard_in_action_round(card_ref)
      start_action_round @game, USSR

      assert_move_accepted @game, USSR, discard(USSR, card_ref)
      assert_nil @game.hint, "The action round should be over"
    end

    # Skips to the end of a turn, with this many action rounds left.
    def start_final_rounds(count)
      @game.action_round.start
      @game.action_round.total = count
    end

    # Reaching Space Station gives the USSR another action round.
    def start_extra_round
      8.times { @game.space_race.advance(USSR) }

      @game.engine.add_work_item(
        Instructions::OptionalActionRound.new(player: USSR)
      )
    end

  end
end
