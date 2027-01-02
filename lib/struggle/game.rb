class Game
  attr_reader :engine,
              :countries, :deck, :turn, :defcon, :china_card, :space_race,
              :cards, :military_ops, :victory_track, :hands, :phasing_player,
              :current_cards, :discards, :removed, :limbo, :victory, :rng,
              :die, :injector, :guard_resolver, :events, :events_in_effect,
              :events_this_turn, :action_round, :headline_phase, :headlines,
              :original_countries, :final_scoring, :ops_modifiers,
              :die_roll_modifiers, :rounds_left, :prevented_events,
              :country_protections, :game_log

  # Uses a fair die, unless given another. A loaded die is handy for tests.
  #
  # Everything else that is left to chance uses the random number generator, so
  # providing one with a known seed allows a game to be repeated.

  def initialize(die: nil, rng: Random.new)
    @injector = Injector.new(self)
    @game_log = GameLog.new

    @cards = Cards.new
    @countries = Countries.new(COUNTRY_DATA)

    @rng = rng
    @die = die || Die.new(rng)
    @deck = Deck.new(rng)
    @turn = TurnMarker.new
    @defcon = Defcon.new
    @victory = Victory.new
    @china_card = ChinaCard.new
    @space_race = SpaceRace.new
    @military_ops = MilitaryOps.new
    @action_round = ActionRound.new
    @victory_track = VictoryTrack.new
    @phasing_player = PhasingPlayer.new
    @headline_phase = HeadlinePhase.new
    @final_scoring = FinalScoring.new
    @events_in_effect = EventsInEffect.new
    @events_this_turn = EventsThisTurn.new
    @prevented_events = PreventedEvents.new(cards, events_in_effect)
    @country_protections = CountryProtections.new(events_in_effect)
    @ops_modifiers = OpsModifiers.new(events_this_turn)
    @die_roll_modifiers = DieRollModifiers.new(events_this_turn)
    @rounds_left = RoundsLeft.new(action_round, space_race, events_this_turn)
    @original_countries = OriginalCountries.new

    @hands = Hands.new
    @headlines = Headlines.new

    # Cards that are currently being played.
    @current_cards = Set.new

    @discards = Set.new
    @removed = Set.new

    # Limbo is for cards that stay on the board but get put into the discard
    # pile once they are canceled (i.e. Shuttle Diplomacy).
    @limbo = Set.new

    @events = Events::Finder.new(injector)
    @guard_resolver = GuardResolver.new(injector)

    @engine = Engine.new
    @engine.injector = injector
  end

  def start
    @engine.add_work_item Instructions::Game.new
  end

  # Changes everything that is left to chance from now on: the dice, shuffling, and cards
  # that are picked at random. The cards that have already been shuffled stay in order.

  def reseed(seed)
    @rng = Random.new(seed)

    die.rng  = rng
    deck.rng = rng
  end

  def accept(move)
    @engine.accept move
  end

  def hint
    @engine.peek
  end

  # Everything that the player could do right now. Empty once the game is over.

  def legal_moves
    possible_moves.select { |move| engine.accepts?(move) }
  end

  # As above, but without checking that each move is allowed. See
  # MoveArbitrator#possible_instructions.

  def possible_moves
    arbitrator = hint

    return [] unless arbitrator

    player = arbitrator.player
    offers = events_this_turn.modifiers(player, AnytimeOffer)

    instructions = arbitrator.possible_instructions +
      offers.flat_map { |offer| offer.possible_instructions(player) }

    instructions.map do |instruction|
      Move.new(player: player, instruction: instruction)
    end
  end

  # Describes one of the possible moves in plain words, such as "Attempt a coup in Iran".
  # Only makes sense while the game is waiting for that move.

  def describe(move)
    move.fill_in_player
    injector.inject(move.instruction)

    hint.describe(move)
  end

  def hand(player)
    hands.get(player)
  end

  def timeline
    case
    when turn.number.nil? && action_round.number.nil?
      :setup
    when headline_phase.active?
      :headline
    when turn.number
      :turn
    else
      :unknown
    end
  end
end
