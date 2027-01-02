require "helper"
require "stringio"

# A player can't take back a move after learning something from it, such as what they
# rolled. So the game counts every time that this happens.

class WhatWasGivenAwayTest < Struggle::Test

  def test_rolling_a_die
    die = Die.new(Random.new(1))

    assert_equal 0, die.rolls

    3.times { die.roll }

    assert_equal 3, die.rolls
  end

  def test_drawing_a_card
    deck = Deck.new
    deck.add [:a, :b, :c]

    assert_equal 0, deck.drawn

    2.times { deck.draw }
    deck.add [:d]

    assert_equal 2, deck.drawn
  end

  # Each of these shows a card that was a secret, or picks one at random.
  def test_events_that_show_a_secret
    %w(CiaCreated LoneGunman AldrichAmesRemix FiveYearPlan GrainSalesToSoviets Terrorism
       MissileEnvy).each do |card_ref|
      game = Game.new
      give_cards game, US,   "DuckAndCover"
      give_cards game, USSR, "Comecon"

      assert_equal 1, reveals(game, card_ref), card_ref
    end
  end

  # There's nothing to learn from an empty hand, as both players can see how many cards the
  # other one has.
  def test_empty_hands
    %w(CiaCreated LoneGunman AldrichAmesRemix FiveYearPlan GrainSalesToSoviets Terrorism
       MissileEnvy).each do |card_ref|
      assert_equal 0, reveals(Game.new, card_ref), card_ref
    end
  end

  # Most events don't. Everybody can already see the board and the discards.
  def test_events_that_show_nothing
    %w(Nato Containment Fidel DuckAndCover AsiaScoring SaltNegotiations).each do |card_ref|
      game = Game.new
      give_cards game, US,   "MarshallPlan"
      give_cards game, USSR, "Comecon"

      assert_equal 0, reveals(game, card_ref), card_ref
    end
  end

  # Only once they are both there. Until then it's a secret.
  def test_headlines
    game = Game.new
    give_cards game, US,   "Nato", "MarshallPlan"
    give_cards game, USSR, "Comecon", "Fidel"

    game.engine.add_work_item Instructions::HeadlinePhase.new

    first, second = 2.times.map do
      before = game.game_log.reveals
      player = game.hint.player

      assert_move_accepted game, player, Instructions::ChooseHeadline.new(
        player: player, card_ref: game.hand(player).first.ref
      )

      game.game_log.reveals - before
    end

    assert_equal 0, first
    assert_operator second, :>, 0
  end

  # Everything else that is left to chance uses the same random numbers. If this finds a
  # change that wasn't counted, then something new has to say that it gave something away.
  # Shuffling is the only exception, as nobody has seen the cards yet.
  def test_nothing_is_forgotten_in_whole_games
    counted = 0

    (1..3).each do |seed|
      game   = GameRecord.new(StringIO.new, seed: seed).game
      random = Random.new(seed)

      shuffles = 0
      deck     = game.deck

      deck.define_singleton_method(:add) do |more|
        shuffles += 1
        super(more)
      end

      while move = game.possible_moves.shuffle(random: random).
                     find { |possible| game.engine.accepts?(possible) }

        before = [game.rng.dup, game.die.rolls + game.game_log.reveals, shuffles]

        game.accept move

        next if before.first == game.rng || before.last != shuffles

        assert_operator game.die.rolls + game.game_log.reveals, :>, before[1],
          "#{move} was left to chance"

        counted += 1
      end
    end

    assert_operator counted, :>, 10
  end

  def reveals(game, card_ref)
    play_event game, card_ref
    game.phasing_player.player = US
    game.hint
    game.game_log.reveals
  end

end
