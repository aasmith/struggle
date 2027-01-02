require "etc"

require "minitest/autorun"
require "minitest/proveit"
require "minitest/gcstats"

# Uses every core, by sharing out the test classes between a process for each of them.
# Threads wouldn't help, as Ruby only runs one of those at a time.
#
# A class is never split up, so give a slow test one of its own. See TypedGamesTest.
#
# With NCPU=1 the tests run one at a time, in this process and without any threads. That's
# for measuring them, as they would get in each other's way otherwise.
ENV["NCPU"] ||= Etc.nprocessors.to_s

if ENV["NCPU"] == "1"
  Minitest.parallel_executor = nil
else
  require "minitest/parallel_fork"
end

require "struggle"

# Generate this immutable instance once and keep it around for all tests.
TEST_CARDS = Cards.new.freeze

# Lots of tests run an instruction by itself, without a game to give it a log, so this
# gives it one of its own. Random games check that it's never needed in a real game.
class WorkItem
  alias game_log_from_game game_log

  def game_log
    game_log_from_game || self.game_log = GameLog.new
  end
end

module Assertions
  def assert_discard(card_ref, instruction)
    assert_kind_of Instructions::Discard, instruction
    assert_equal card_ref, instruction.card_ref
  end

  def assert_remove(card_ref, instruction)
    assert_kind_of Instructions::Remove, instruction
    assert_equal card_ref, instruction.card_ref
  end

  def assert_award_vp(amount, player, instruction)
    assert_kind_of Instructions::AwardVictoryPoints, instruction
    assert_equal amount, instruction.amount
    assert_equal player, instruction.player
  end

  # Winning takes two instructions: one to declare the winner, and one to end
  # the game.
  def assert_winner(player, instructions)
    declare, terminate = instructions

    assert_instance_of Instructions::DeclareWinner, declare
    assert_equal player, declare.player

    assert_instance_of Instructions::EndGame, terminate
  end

  def assert_war_victory(country_name, instruction, vp:, military_ops:)
    assert_instance_of Instructions::WarVictory, instruction
    assert_equal country_name, instruction.country_name
    assert_equal vp,           instruction.vp_award
    assert_equal military_ops, instruction.military_ops
  end

  def assert_war_loss(country_name, instruction, military_ops:)
    assert_instance_of Instructions::WarLoss, instruction
    assert_equal country_name, instruction.country_name
    assert_equal military_ops, instruction.military_ops
  end

  # Makes a move in the given game, expecting it to be allowed.
  def assert_move_accepted(game, player, instruction)
    move = Move.new(player: player, instruction: instruction)

    game.accept move

    assert move.executed?, "Should be accepted: #{move}"
  end

  # Makes a move in the given game, expecting it to be rejected.
  def assert_move_rejected(game, player, instruction)
    move = Move.new(player: player, instruction: instruction)

    game.accept move

    refute move.executed?, "Should be rejected: #{move}"
  end

  # Gives a player one of their own cards, expecting that it can't be played for
  # the event. It should still be possible to play it for operations.
  def assert_event_prevented(game, player, card_ref)
    start_action_round game, player, holding: [card_ref]

    event, influence = [EVENT, INFLUENCE].map do |card_action|
      Instructions::PlayCard.new(
        player: player, card_ref: card_ref, card_action: card_action
      )
    end

    assert_move_rejected game, player, event
    assert_move_accepted game, player, influence
  end

  # Gives a player one of their own cards, expecting that it can be played for the
  # event.
  def assert_event_allowed(game, player, card_ref)
    start_action_round game, player, holding: [card_ref]

    assert_move_accepted game, player, Instructions::PlayCard.new(
      player: player, card_ref: card_ref, card_action: EVENT
    )
  end

  def assert_influence(game, country_name, us: 0, ussr: 0)
    country = game.countries.find(country_name)

    assert_equal us,   country.influence(US),   "US in #{country_name}"
    assert_equal ussr, country.influence(USSR), "USSR in #{country_name}"
  end

end

class Struggle::Test < Minitest::Test

  include Assertions

  parallelize_me!
  make_my_diffs_pretty!
  prove_it!

  def generate_countries(*names)
    names.map do |name|
      [name, 1, false, "Region", []]
    end
  end

  # A new game that is about to play the given card's event.
  def game_with_event(card_ref, **args)
    game = Game.new(**args)
    play_event game, card_ref
    game
  end

  # Plays the event as if it's the start of an action round or headline, so that
  # influence can be placed afterwards.
  def play_event(game, card_ref, **args)
    game.engine.add_work_item(
      Instructions::SnapshotCountries.new,
      game.events.find(card_ref, **args)
    )
  end

  # What is added to the log of the game during the block?
  def lines_from(game)
    before = game.game_log.lines.size

    yield

    game.game_log.lines.drop(before)
  end

  def add_influence(player, country_name, amount = 1)
    Instructions::AddInfluence.new(
      influence: player, amount: amount, country_name: country_name
    )
  end

  def remove_influence(player, country_name, amount = 1)
    Instructions::RemoveInfluence.new(
      influence: player, amount: amount, country_name: country_name
    )
  end

  def play_card(player, card_ref, card_action)
    Instructions::PlayCard.new(
      player: player, card_ref: card_ref, card_action: card_action
    )
  end

  def discard(player, card_ref)
    Instructions::DiscardFromHand.new(player: player, card_ref: card_ref)
  end

  def give_cards(game, player, *card_refs)
    card_refs.each do |card_ref|
      game.hands.add(player, game.cards.find_by_ref(card_ref))
    end
  end

  # Starts an action round for the player, after adding cards to their hand. The
  # game then waits for them to play one.
  def start_action_round(game, player, holding: [])
    give_cards game, player, *holding

    game.engine.add_work_item(
      Instructions::PlayerActionRound.new(player: player)
    )
  end

  # Plays the event of a card that doesn't need any moves, so that its effects
  # last for the rest of the test.
  def put_in_effect(game, card_ref, by:)
    game.phasing_player.player = by
    game.engine.add_work_item game.events.find(card_ref)
    game.hint
  end

  # Attempts a coup with 4 ops, after giving the opponent plenty of influence to
  # lose. Returns the amount that was removed.
  def influence_removed_by_coup(game, player, country_name)
    country = game.countries.find(country_name)
    country.add_influence(player.opponent, 9)

    game.engine.add_work_item Arbitrators::Coup.new(
      player: player, ops_counter: OpsCounter.new(4)
    )

    assert_move_accepted game, player, Instructions::Coup.new(
      player: player, country_name: country_name
    )

    9 - country.influence(player.opponent)
  end

  # How many points is a card worth to the player right now? Ignores any bonus
  # for only playing in a region.
  def ops_value(game, player, card_ref)
    ops_counter(game, player, card_ref).base_value
  end

  # As above, but with all of the points being spent in the given country.
  def ops_value_in(country_name, game, player, card_ref)
    ops_counter(game, player, card_ref).
      value_for_country(game.countries.find(country_name))
  end

  def ops_counter(game, player, card_ref)
    game.cards.find_by_ref(card_ref).
      ops_counter(game.ops_modifiers.for(player))
  end

  # Gives the player a card, which they then choose as their headline.
  def choose_headline(game, player, card_ref)
    game.hands.add(player, game.cards.find_by_ref(card_ref))

    assert_move_accepted game, player, Instructions::ChooseHeadline.new(
      player: player, card_ref: card_ref
    )
  end

  # Plays a scoring event in a new game, where each player only controls the
  # given countries. Returns the points awarded, which are positive for the US
  # and negative for the USSR.
  def score_region(event, us: [], ussr: [])
    play_with_control(event, us: us, ussr: ussr).victory_track.score
  end

  # Plays an event in a new game, where each player only controls the given
  # countries. Returns the game.
  def play_with_control(event, us: [], ussr: [])
    game = Game.new

    us.each   { |name| take_control(game, US,   name) }
    ussr.each { |name| take_control(game, USSR, name) }

    game.engine.add_work_item event.new
    game.hint

    game
  end

  def take_control(game, player, country_name)
    country = game.countries.find(country_name)
    country.add_influence(player, country.stability)
  end

  # Fights a war in the given country, on a board without any influence to
  # affect the roll.
  def invade(war, country_name, roll:)
    game     = Game.new(die: OneSidedDie.new(roll))
    invasion = war.new(country_name: country_name)

    invasion.player = USSR
    game.injector.inject(invasion)

    invasion.execute
  end

end

module InstructionTests end
module ArbitratorTests end
module GuardTests end
module CardEventTests end

# Commonly used fake / empty test classes

class EmptyMove < Move
  def initialize(**args)
    @label = args.delete(:label)
    super(**args)

    @executed = false
  end

  def execute
    @executed = true
  end

  def executed?
    @executed
  end
end

class EmptyInstruction < Instruction
  def action
  end
end

class FakeCountries < Struct.new(:country)
  def find(x)
    country
  end
end

class OneSidedDie
  def initialize(n)
    @n = n
  end

  def roll
    @n
  end
end

class ProgrammedDie
  def initialize(*seq)
    @seq = seq.dup
  end

  def roll
    @seq.shift or raise SequenceEmpty, "No more rolls left in sequence"
  end

  SequenceEmpty = Class.new(ArgumentError)
end

# A counter that doesnt expect any modifers, applies no bounds,
# and therefore has a very simple life.

class SimpleOpsCounter
  def initialize(amount)
    @amount = amount
  end

  def accepts?(things)
    @amount - things.size >= 0
  end

  def accept(things)
    @amount -= things.size
  end

  def done?
    @amount.zero?
  end

  def points_left
    @amount
  end
end


# A DEFCON that knows only the extremes.

class BlanketDefcon
  def initialize(prevents_everything:)
    @prevents_everything = prevents_everything
  end

  def affects?(*)
    @prevents_everything
  end
end

# Always allows the move.

class AgreeableGuard
  def initialize(*); end

  def allows?
    true
  end
end

# Nope

class DisagreeableGuard
  def initialize(*); end

  def allows?
    false
  end
end

# Always returns the assigned guard.

class FixedGuardResolver
  def initialize(guard)
    @guard = guard
  end

  def resolve(*)
    @guard
  end
end

class FakeInjector
  def initialize
    @injected = []
  end

  def inject(target)
    @injected << target
  end

  def injected?(thing)
    @injected.include? thing
  end
end


# No dot printing right now, thx
#module Minitest
#  class ProgressReporter
#    undef record
#    def record _
#    end
#  end
#end
