require "helper"
require "referee"

# The referee has to notice when the game gets a rule wrong, so these break the
# rules on purpose. Random games are what show that it agrees with the real ones.
# See RandomPlayTest.

class RefereeTest < Struggle::Test

  ## Influence

  def test_influence
    start US, "DuckAndCover", INFLUENCE

    assert_agrees add_influence(US, "Canada", 3)
  end

  # Costs 2 each until the US loses control, and then 1.
  def test_influence_that_breaks_control
    start USSR, "MuslimRevolution", INFLUENCE do
      influence "Poland", ussr: 1, us: 5
    end

    assert_agrees add_influence(USSR, "Poland", 2)
  end

  def test_influence_that_is_too_cheap
    start USSR, "MuslimRevolution", INFLUENCE do
      influence "Poland", ussr: 1, us: 5
    end

    break_rule(@game.hint, :price_of_influence) { |*| 1 }

    assert_disagrees "USSR spent 5 points, but only has 4",
      add_influence(USSR, "Poland", 3)
  end

  def test_influence_creep
    start US, "DuckAndCover", INFLUENCE do
      influence "Panama", us: 1
    end

    assert_agrees add_influence(US, "Colombia")

    arbitrator = @game.hint
    break_rule(arbitrator, :original_countries) { countries }

    assert_disagrees "US can't reach Ecuador", add_influence(US, "Ecuador")
  end

  # Romania is next to Turkey. The US had influence there when the round began, but
  # then removed it to cancel the crisis. Only the start of the round matters.
  def test_influence_next_to_a_country_that_was_given_up_during_the_round
    prepare(rolls: []) do
      influence "Turkey", us: 2
      put_in_effect @game, "CubanMissileCrisis", by: USSR
    end

    start_action_round @game, US, holding: %w(DuckAndCover)

    make_move Events::CardEvents::CubanMissileCrisis::RemoveMissiles.new(
      player: US, country_name: "Turkey"
    )

    make_move play_card(US, "DuckAndCover", INFLUENCE)

    assert_agrees add_influence(US, "Romania")
  end

  ## The value of a card

  # The same examples as in DESIGN.md.
  def test_value_in_southeast_asia
    [
      [4, %w(BrezhnevDoctrine RedScarePurge),  4],
      [4, %w(BrezhnevDoctrine VietnamRevolts), 5],
      [3, %w(BrezhnevDoctrine VietnamRevolts), 5],
      [1, %w(RedScarePurge VietnamRevolts),    1]
    ].each do |printed_value, events, value|
      operations = Referee::Operations.new(printed_value, events)

      assert_equal value, operations.value([country("Vietnam")])
    end
  end

  def test_value_of_the_china_card
    operations = Referee::Operations.new(4, [], china_card: true)

    assert_equal 5, operations.value([country("Vietnam"), country("Japan")])
    assert_equal 4, operations.value([country("Vietnam"), country("Iran")])
  end

  ## Coups

  # 5 + 3 ops - double the stability of 2 = 4
  def test_coup
    start_coup

    assert_agrees coup(USSR, "Panama")
    assert_influence @game, "Panama", ussr: 3
  end

  def test_coup_with_the_wrong_result
    start_coup

    attempt = coup(USSR, "Panama")
    leave_out attempt, Instructions::AddInfluence

    assert_disagrees(
      "The coup in Panama by USSR should be " \
      "#{{ "US in Panama" => -1, "USSR in Panama" => 3 }}, " \
      "not #{{ "US in Panama" => -1 }}", attempt
    )
  end

  def test_battleground_coup_that_does_not_lower_defcon
    start_coup

    attempt = coup(USSR, "Panama")
    leave_out attempt, Instructions::DegradeDefcon

    assert_disagrees "DEFCON lost after the coup by USSR should be 1, not 0",
      attempt
  end

  def test_coup_without_any_military_ops
    start_coup

    attempt = coup(USSR, "Panama")
    leave_out attempt, Instructions::IncrementMilitaryOps

    assert_disagrees "Military ops from the coup by USSR should be 3, not 0",
      attempt
  end

  def test_nuclear_subs
    start US, "DuckAndCover", COUP, rolls: [1] do
      influence "Panama", ussr: 1
      put_in_effect @game, "NuclearSubs", by: US
    end

    assert_agrees coup(US, "Panama")
  end

  def test_coup_that_defcon_rules_out
    start USSR, "Comecon", COUP, rolls: [1] do
      influence "Italy", us: 1
      influence "Panama", us: 1
      @game.defcon.set(4)
    end

    break_rule(@game.hint, :defcon_affects?) { |*| false }

    assert_disagrees "USSR can't target Italy at DEFCON 4", coup(USSR, "Italy")
  end

  # Doesn't count towards military ops, and can be in Europe at DEFCON 2.
  def test_free_coup
    start_free_coup

    assert_agrees coup(US, "Bulgaria")
  end

  def test_free_coup_that_counts_towards_military_ops
    start_free_coup

    free_coup = @game.hint.choices.grep(Arbitrators::FreeCoup).first
    break_rule(free_coup, :free?) { false }

    assert_disagrees "Military ops from the coup by US should be 0, not 3",
      coup(US, "Bulgaria")
  end

  def test_coup_in_the_missile_crisis
    start_coup { put_in_effect @game, "CubanMissileCrisis", by: US }

    assert_agrees coup(USSR, "Panama")
    assert_equal US, @game.victory.winner
  end

  def test_coup_that_should_have_lost_the_game
    start_coup { put_in_effect @game, "CubanMissileCrisis", by: US }

    attempt = coup(USSR, "Panama")
    break_rule(attempt, :lose_game) { |*| [] }

    assert_disagrees(
      "The winner after a coup in the crisis by USSR should be US, not nil",
      attempt
    )
  end

  ## Realignment

  # The USSR has more influence, and controls Poland. East Germany isn't next to
  # either superpower. 3 + 2 beats 4, so the US loses 1.
  def test_realignment
    start_realignment

    assert_agrees realign(USSR, "East Germany")
    assert_influence @game, "East Germany", ussr: 3, us: 1
  end

  def test_realignment_that_ignores_neighbors
    start_realignment

    attempt = realign(USSR, "East Germany")
    break_rule(attempt, :bonuses) { |*| 0 }

    assert_disagrees(
      "The realignment of East Germany by USSR should be " \
      "#{{ "US in East Germany" => -1 }}, " \
      "not #{{ "USSR in East Germany" => -1 }}", attempt
    )
  end

  def test_too_many_realignments
    start USSR, "Nasser", REALIGNMENT, rolls: [1, 1, 1, 1] do
      influence "Panama", us: 5
    end

    counter = @game.hint.ops_counter
    break_rule(counter, :done?)    { false }
    break_rule(counter, :accepts?) { |*| true }
    break_rule(counter, :accept)   { |*| nil }

    assert_agrees realign(USSR, "Panama")

    assert_disagrees "USSR realigned 2 times, but only has 1 points",
      realign(USSR, "Panama")
  end

  ## The space race

  def test_space_race
    [[3, 1], [4, 0]].each do |roll, spaces|
      start_space_race "Fidel", rolls: [roll]

      assert_agrees play_card(USSR, "Fidel", SPACE)
      assert_equal spaces, @game.space_race.position(USSR)
    end
  end

  # The first space needs a 3 or less.
  def test_space_race_with_the_wrong_result
    start_space_race "Fidel", rolls: [4]

    break_rule(@game.space_race, :entry_requirement) do |_|
      SpaceRace::EntryRequirement.new(2, 1..6)
    end

    assert_disagrees(
      "The number of spaces advanced after rolling 4 by USSR should be 0, " \
      "not 1", play_card(USSR, "Fidel", SPACE)
    )
  end

  def test_space_race_with_a_card_that_is_too_small
    start_space_race "Nasser", rolls: [1]

    allow_everything

    assert_disagrees "USSR can't reach space 1 with 1 ops",
      play_card(USSR, "Nasser", SPACE)
  end

  def test_space_race_without_an_attempt_left
    start_space_race "Fidel", rolls: [1] do
      @game.space_race.attempt(USSR)
    end

    allow_everything

    assert_disagrees "USSR has already had 1 space race attempts",
      play_card(USSR, "Fidel", SPACE)
  end

  # Animal in Space.
  def test_space_race_with_a_second_attempt
    start_space_race "Fidel", rolls: [1] do
      2.times { @game.space_race.advance(USSR) }
      @game.space_race.attempt(USSR)
    end

    assert_agrees play_card(USSR, "Fidel", SPACE)
  end

  def test_spaced_card_that_still_has_its_event
    start_space_race "DuckAndCover", rolls: [1]

    attempt = play_card(USSR, "DuckAndCover", SPACE)
    break_rule(attempt, :space) { [event, super()] }

    assert_disagrees "USSR spaced a card, but its event still happened", attempt
  end

  def start_space_race(card_ref, rolls:, &block)
    prepare(rolls: rolls, &block)
    start_action_round @game, USSR, holding: [card_ref]
  end

  # Every card can be played for anything.
  def allow_everything
    break_rule(@game.guard_resolver, :resolve) { |*| AgreeableGuard.new }
  end

  def start_coup
    start USSR, "Comecon", COUP, rolls: [5] do
      influence "Panama", us: 1
      yield if block_given?
    end
  end

  def start_free_coup
    start US, "TearDownThisWall", EVENT, rolls: [6] do
      influence "Bulgaria", ussr: 2
      @game.defcon.set(2)
    end
  end

  def start_realignment
    start USSR, "Comecon", REALIGNMENT, rolls: [3, 4] do
      influence "East Germany", ussr: 3, us: 2
      influence "Poland", ussr: 3
    end
  end

  # Plays a card in a new action round, with the referee watching. The block sets up
  # the board first.
  def start(player, card_ref, card_action, rolls: [], &block)
    prepare(rolls: rolls, &block)

    start_action_round @game, player, holding: [card_ref]

    make_move play_card(player, card_ref, card_action)
  end

  def prepare(rolls:)
    die = Referee::RecordedDie.new(ProgrammedDie.new(*rolls))

    @game    = Game.new(die: die)
    @referee = Referee.new(@game, die)

    yield if block_given?
  end

  def make_move(instruction)
    player = instruction.respond_to?(:player) && instruction.player
    move   = Move.new(
      player: player || instruction.influence, instruction: instruction
    )

    @referee.before_move(@game.hint)
    @game.accept move

    assert move.executed?, "Should be accepted: #{move}"

    @referee.after_move(move)
  end

  def assert_agrees(instruction)
    make_move instruction
  end

  def assert_disagrees(message, instruction)
    error = assert_raises(Referee::Disagrees) { make_move instruction }

    assert_equal message, error.message
  end

  # Replaces one of the game's own rules, only for this object.
  def break_rule(object, name, &block)
    object.define_singleton_method(name, &block)
  end

  def leave_out(instruction, type)
    break_rule(instruction, :action) { super().reject { |i| type === i } }
  end

  def influence(country_name, us: 0, ussr: 0)
    country = @game.countries.find(country_name)

    country.add_influence(US,   us)
    country.add_influence(USSR, ussr)
  end

  def country(name)
    Countries.new(COUNTRY_DATA).find(name)
  end

  def coup(player, country_name)
    Instructions::Coup.new(player: player, country_name: country_name)
  end

  def realign(player, country_name)
    Instructions::Realignment.new(player: player, country_name: country_name)
  end

end
