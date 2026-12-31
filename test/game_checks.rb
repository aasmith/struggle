# Checks that hold in any game, no matter which moves are made. Finds bugs that
# don't crash the game, such as a card that goes missing.
#
# These only look at the state of the game, instead of working out what should have
# happened. That needs a proper test.

class GameChecks

  Broken = Class.new(StandardError)

  attr_reader :game

  def initialize(game)
    @game = game

    @removed = []
    @space_race = { US => 0, USSR => 0 }
  end

  # The game is waiting for a move from the arbitrator.

  def before_move(arbitrator)
    case arbitrator
    when Events::CardEvents::GrainSalesToSoviets::DrawnCardPlay
      # Happens during a round, not at the start of one.
    when Arbitrators::CardPlay
      check_start_of_round(arbitrator) unless arbitrator.previous_card
    when Arbitrators::HeadlineChoice
      check_start_of_turn(arbitrator)
    end
  end

  # A move has been accepted, and everything that it led to has happened.

  def after_move
    check_cards
    check_removed_cards
    check_limits
    check_space_race
    check_game_over
  end

  # The +before+ is what #snapshot returned before the move was made.

  def after_rejected_move(before)
    after = snapshot

    changed = before.keys.reject { |name| before[name] == after[name] }

    check "A rejected move changed: #{changed.join(", ")}", changed.empty?
  end

  # The game has ended. The reason should agree with the state of the game.

  def after_game(last_move)
    winner = game.victory.winner
    reason = game.victory.reason

    agrees = case reason
             when "20 Victory Points"
               winner == leader && score.abs >= 20

             when /^DEFCON set to 1/
               winner == game.phasing_player.player.opponent && game.defcon.one?

             when /Cuban Missile Crisis/
               winner == last_move.player.opponent &&
                 Instructions::Coup === last_move.instruction

             when "Scoring card held"
               game.hand(winner.opponent).any?(&:scoring?)

             when "Control of Europe during scoring"
               europe.controlled_by?(winner)

             when "Wargames"
               winner == leader

             when "Final Scoring"
               winner == leader && game.turn.number == 11
             end

    check "#{winner} should not win because of #{reason.inspect}, with a " \
          "score of #{score} and DEFCON at #{game.defcon.value}", agrees

    check_log
  end

  # Everything that a player could change by making a move.

  def snapshot
    arbitrator = game.engine.peek!

    {
      cards:       locations,
      influence:   game.countries.map { |c| [c.influence(US), c.influence(USSR)] },
      score:       score,
      defcon:      game.defcon.value,
      military:    players.map { |p| game.military_ops.value(p) },
      space_race:  players.map { |p| game.space_race.position(p) },
      attempts:    players.map { |p| game.space_race.attempts(p) },
      china_card:  [game.china_card.holder, game.china_card.playable],
      in_effect:   game.events_in_effect.to_a,
      this_turn:   players.map { |p| game.events_this_turn.affecting(p) },
      game_over:   game.victory.reason,
      log:         game.game_log.lines.size,
      waiting_for: arbitrator.object_id,
      progress:    progress(arbitrator)
    }
  end

  private

  def check(message, passed)
    raise Broken, message unless passed
  end

  # Everything that happened was given the log of this game. The test helper gives an
  # instruction its own log if it doesn't have one, which would hide a mistake.

  def check_log
    history = game.engine.instance_variable_get(:@history)

    stray = history.find { |item| !item.game_log.equal?(game.game_log) }

    check "#{stray.class} doesn't use the log of the game", stray.nil?
  end

  # Every card is in exactly one place. A card that is being played may already be
  # in the pile that it ends up in.

  def check_cards
    found = Hash.new { |hash, ref| hash[ref] = [] }

    locations.each do |place, refs|
      refs.each { |ref| found[ref] << place }
    end

    found.each do |ref, places|
      check "#{ref} is in #{places.join(" and ")}", places.one?
    end

    missing    = in_play - found.keys - refs(game.current_cards)
    unexpected = found.keys - in_play

    # The game can end while a card is on its way somewhere.
    check "#{missing.join(", ")} is missing", missing.empty? || game_over?

    check "#{unexpected.join(", ")} should not be here", unexpected.empty?
  end

  # The cards of each phase join the deck at the start of it. The China Card is
  # never in the deck, a hand, or any of the piles.

  def in_play
    turn = game.turn.number || 1

    phases = [:early]
    phases << :mid  if turn >= 4
    phases << :late if turn >= 8

    @in_play ||= {}
    @in_play[phases] ||= game.cards.
      select { |card| phases.include?(card.phase) && !card.china_card? }.
      map(&:ref)
  end

  def locations
    headlines = players.map { |player| game.headlines.get(player) }.compact

    {
      "the deck"          => refs(deck),
      "the US hand"       => refs(game.hand(US)),
      "the USSR hand"     => refs(game.hand(USSR)),
      "the headlines"     => refs(headlines),
      "the discards"      => refs(game.discards),
      "the removed cards" => refs(game.removed),
      "limbo"             => refs(game.limbo)
    }
  end

  def refs(cards)
    cards.map(&:ref)
  end

  # Nothing in the game can look at the cards in the deck, only draw them.

  def deck
    game.deck.instance_variable_get(:@cards)
  end

  def check_removed_cards
    removed  = refs(game.removed)
    returned = @removed - removed

    check "#{returned.join(", ")} was removed, but came back", returned.empty?

    # They could only be here because of their event.
    unstarred = refs(game.removed.reject(&:remove_after_event))

    check "#{unstarred.join(", ")} should never be removed", unstarred.empty?

    @removed = removed
  end

  def check_limits
    check "DEFCON is #{game.defcon.value}", (1..5).include?(game.defcon.value)

    negative = game.countries.select do |country|
      country.influence(US) < 0 || country.influence(USSR) < 0
    end

    check "Influence is negative in #{negative.join(", ")}", negative.empty?

    players.each do |player|
      military_ops = game.military_ops.value(player)

      check "#{player} has #{military_ops} military ops",
        (0..5).include?(military_ops)
    end

    check "It is turn #{game.turn.number}",
      game_over? || (1..10).include?(game.turn.number || 1)
  end

  def check_space_race
    players.each do |player|
      position = game.space_race.position(player)

      check "#{player} is at #{position} on the space race",
        (@space_race[player]..SpaceRace::MAX_POSITION).include?(position)

      check "#{player} has had too many space race attempts",
        game.space_race.attempts(player) <= 2

      @space_race[player] = position
    end
  end

  def check_game_over
    if game_over?
      check "The game is over, but is still waiting", game.hint.nil?
    else
      check "DEFCON is at 1, but the game isn't over", !game.defcon.one?
      check "The score is #{score}, but the game isn't over", score.abs < 20
    end
  end

  def check_start_of_round(arbitrator)
    check_no_leftovers

    check "#{arbitrator.player} is not the phasing player",
      game.phasing_player.player == arbitrator.player
  end

  def check_start_of_turn(arbitrator)
    check_no_leftovers

    players.each do |player|
      leftovers = game.events_this_turn.affecting(player)

      check "#{leftovers.join(", ")} should have ended with the turn",
        leftovers.empty?

      check "#{player} already has a space race attempt",
        game.space_race.attempts(player).zero?

      check "#{player} already has military ops",
        game.military_ops.value(player).zero?
    end

    hand_size = game.turn.early_phase? ? 8 : 9

    check "#{arbitrator.player} should have #{hand_size} cards",
      game.hand(arbitrator.player).size == hand_size
  end

  def check_no_leftovers
    leftovers = refs(game.current_cards)

    check "#{leftovers.join(", ")} is still being played", leftovers.empty?
  end

  # How far the arbitrator has got. Leaves out whatever is injected, as that is part
  # of the game.

  def progress(arbitrator)
    return unless arbitrator

    injected = arbitrator.class.needs.map { |name| :"@#{name}" }

    (arbitrator.instance_variables - injected).to_h do |name|
      value = arbitrator.instance_variable_get(name)

      # These can change without becoming a different object.
      value = case value
              when Array, Hash then value.dup
              when OpsCounter  then value.inspect
              else value
              end

      [name, value]
    end
  end

  def players
    [US, USSR]
  end

  def score
    game.victory_track.score
  end

  def leader
    game.victory_track.leader
  end

  def game_over?
    !game.victory.reason.nil?
  end

  def europe
    Region.new(game.countries.select { |country| country.in?(Europe) })
  end

end
