require "helper"

class TestGame < Struggle::Test

  # The only events that pick a card at random. Any others should be added here.
  RANDOM_EVENTS = %w(Terrorism FiveYearPlan)

  # Allows a game to be played again, by using the same seed.
  def test_same_seed_has_same_outcomes
    10.times do |seed|
      assert_equal random_outcomes(seed), random_outcomes(seed)
    end

    refute_equal random_outcomes(1), random_outcomes(2)
  end

  # Everything that is left to chance: the deal, the cards picked by events,
  # and the die.
  def random_outcomes(seed)
    game = Game.new(rng: Random.new(seed))
    game.start
    game.hint

    hands = [US, USSR].map { |player| game.hand(player).map(&:ref) }

    picks = RANDOM_EVENTS.map do |card_ref|
      game.events.find(card_ref).execute.map(&:inspect)
    end

    rolls = 5.times.map { game.die.roll }

    [hands, picks, rolls]
  end

end
