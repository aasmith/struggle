##
# An enumerable database of +Card+s.
#
# The descriptions are for the players to read, and the game doesn't use them.
#
class Cards
  include Enumerable

  def initialize(cards = generate_cards)
    # By ref, as they are looked up all the time.
    @cards = cards.to_h { |card| [card.ref, card] }
  end

  def find_by_ref(ref)
    @cards.fetch(ref) do
      raise CardNotFoundError, "No card found with reference #{ref.inspect}"
    end
  end

  CardNotFoundError = Class.new(RuntimeError)

  def each(&block)
    @cards.each_value(&block)
  end

  def inspect
    "<Card Database>"
  end

  def generate_cards
    [
      Card.new(
        ref: "AsiaScoring",
        id: 1,
        name: "Asia Scoring",
        description: "Presence: 3; Domination: 7; Control: 9; +1 VP per controlled " \
          "Battleground country in Region; +1 VP per country controlled that is adjacent " \
          "to enemy superpower; MAY NOT BE HELD",
        phase: :early,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "EuropeScoring",
        id: 2,
        name: "Europe Scoring",
        description: "Presence: 3; Domination: 7; Control: Automatic Victory; +1 VP per " \
          "controlled Battleground country in Region; +1 VP per country controlled that " \
          "is adjacent to enemy superpower; MAY NOT BE HELD",
        phase: :early,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "MiddleEastScoring",
        id: 3,
        name: "Middle East Scoring",
        description: "Presence: 3; Domination: 5; Control: 7; +1 VP per controlled " \
          "Battleground country in Region; MAY NOT BE HELD",
        phase: :early,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "DuckAndCover",
        id: 4,
        name: "Duck and Cover",
        description: "Degrade the DEFCON one level. Then US player earns VP equal to 5 minus " \
          "the current DEFCON level.",
        phase: :early,
        ops: 3,
        side: US,
      ),
      Card.new(
        ref: "FiveYearPlan",
        id: 5,
        name: "Five Year Plan",
        description: "USSR player must randomly discard one card. If the card has a US " \
          "associated Event, the Event occurs immediately. If the card has a USSR " \
          "associated Event or an Event applicable to both players, then the card must be " \
          "discarded without triggering the Event.",
        phase: :early,
        ops: 3,
        side: US,
      ),
      Card.new(
        ref: "TheChinaCard",
        id: 6,
        name: "The China Card",
        description: "This card begins the game with the USSR. When played, the player " \
          "receives +1 Operations to the Operations value of this card if it uses all its " \
          "Operations in Asia. It is passed to the opponent once played. A player receives " \
          "1 VP for holding this card at the end of Turn 10.",
        phase: :early,
        ops: 4,
        side: nil,
      ),
      Card.new(
        ref: "SocialistGovernments",
        id: 7,
        name: "Socialist Governments",
        description: "Remove a total of 3 US Influence from any countries in Western " \
          "Europe (removing no more than 2 Influence per country). This Event cannot be " \
          "used after the “#83 – The Iron Lady” Event has been played.",
        phase: :early,
        ops: 3,
        side: USSR,
        prevented_by: "TheIronLady",
      ),
      Card.new(
        ref: "Fidel",
        id: 8,
        name: "Fidel",
        description: "Remove all US Influence from Cuba. USSR adds sufficient Influence in " \
          "Cuba for Control.",
        phase: :early,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "VietnamRevolts",
        id: 9,
        name: "Vietnam Revolts",
        description: "Add 2 USSR Influence to Vietnam. For the remainder of the turn, the " \
          "USSR receives +1 Operations to the Operations value of a card that uses all its " \
          "Operations in Southeast Asia.",
        phase: :early,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Blockade",
        id: 10,
        name: "Blockade",
        description: "Unless the US immediately discards a card with an Operations value " \
          "of 3 or more, remove all US Influence from West Germany.",
        phase: :early,
        ops: 1,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "KoreanWar",
        id: 11,
        name: "Korean War",
        description: "North Korea invades South Korea. Roll a die and subtract (-1) from " \
          "the die roll for every US controlled country adjacent to South Korea. On a " \
          "modified die roll of 4-6, the USSR receives 2 VP and replaces all US Influence " \
          "in South Korea with USSR Influence. The USSR adds 2 to its Military Operations " \
          "Track.",
        phase: :early,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "RomanianAbdication",
        id: 12,
        name: "Romanian Abdication",
        description: "Remove all US Influence from Romania. The USSR adds sufficient " \
          "Influence to Romania for Control.",
        phase: :early,
        ops: 1,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "ArabIsraeliWar",
        id: 13,
        name: "Arab-Israeli War",
        description: "Pan-Arab Coalition invades Israel. Roll a die and subtract (-1) from " \
          "the die roll for Israel, if it is US controlled, and for every US controlled " \
          "country adjacent to Israel. On a modified die roll of 4-6, the USSR receives 2 " \
          "VP and replaces all US Influence in Israel with USSR Influence. The USSR adds 2 " \
          "to its Military Operations Track. This Event cannot be used after the “#65 – " \
          "Camp David Accords” Event has been played.",
        phase: :early,
        ops: 2,
        side: USSR,
        prevented_by: "CampDavidAccords",
      ),
      Card.new(
        ref: "Comecon",
        id: 14,
        name: "Comecon",
        description: "Add 1 USSR Influence to each of 4 non-US controlled countries of " \
          "Eastern Europe.",
        phase: :early,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Nasser",
        id: 15,
        name: "Nasser",
        description: "Add 2 USSR Influence to Egypt. The US removes half, rounded up, of " \
          "its Influence from Egypt.",
        phase: :early,
        ops: 1,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "WarsawPactFormed",
        id: 16,
        name: "Warsaw Pact Formed",
        description: "Remove all US influence from 4 countries in Eastern Europe or add 5 " \
          "USSR Influence to any countries in Eastern Europe (adding no more than 2 " \
          "Influence per country). This Event allows the “#21 – NATO” card to be played as " \
          "an Event.",
        phase: :early,
        ops: 3,
        side: USSR,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "DeGaulleLeadsFrance",
        id: 17,
        name: "De Gaulle Leads France",
        description: "Remove 2 US Influence from France and add 1 USSR Influence to " \
          "France. This Event cancels the effect(s) of the “#21 – NATO” Event for France " \
          "only.",
        phase: :early,
        ops: 3,
        side: USSR,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "CapturedNaziScientist",
        id: 18,
        name: "Captured Nazi Scientist",
        description: "Move the Space Race Marker ahead by 1 space.",
        phase: :early,
        ops: 1,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "TrumanDoctrine",
        id: 19,
        name: "Truman Doctrine",
        description: "Remove all USSR Influence from a single uncontrolled country in " \
          "Europe.",
        phase: :early,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "OlympicGames",
        id: 20,
        name: "Olympic Games",
        description: "This player sponsors the Olympics. The opponent must either " \
          "participate or boycott. If the opponent participates, each player rolls a die " \
          "and the sponsor adds 2 to their roll. The player with the highest modified die " \
          "roll receives 2 VP (reroll ties). If the opponent boycotts, degrade the DEFCON " \
          "level by 1 and the sponsor may conduct Operations as if they played a 4 Ops " \
          "card.",
        phase: :early,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "Nato",
        id: 21,
        name: "NATO",
        description: "The USSR cannot make Coup Attempts or Realignment rolls against any " \
          "US controlled countries in Europe. US controlled countries in Europe cannot be " \
          "attacked by play of the “#36 – Brush War” Event. This card requires prior play " \
          "of either the “#16 – Warsaw Pact Formed” or “#23 – Marshall Plan” Event(s) in " \
          "order to be played as an Event.",
        phase: :early,
        ops: 4,
        side: US,
        remove_after_event: true,
        display_after_event: true,
        needs_event: %w(MarshallPlan WarsawPactFormed)
      ),
      Card.new(
        ref: "IndependentReds",
        id: 22,
        name: "Independent Reds",
        description: "Add US Influence to either Yugoslavia, Romania, Bulgaria, Hungary, " \
          "or Czechoslovakia so that it equals the USSR Influence in that country.",
        phase: :early,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "MarshallPlan",
        id: 23,
        name: "Marshall Plan",
        description: "Add 1 US Influence to each of any 7 non-USSR controlled countries in " \
          "Western Europe. This Event allows the “#21 – NATO” card to be played as an " \
          "Event.",
        phase: :early,
        ops: 4,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "IndoPakistaniWar",
        id: 24,
        name: "Indo-Pakistani War",
        description: "India invades Pakistan or vice versa (player’s choice). Roll a die " \
          "and subtract (-1) from the die roll for every enemy controlled country adjacent " \
          "to the target of the invasion (India or Pakistan). On a modified die roll of " \
          "4-6, the player receives 2 VP and replaces all the opponent’s Influence in the " \
          "target country with their Influence. The player adds 2 to its Military " \
          "Operations Track.",
        phase: :early,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "Containment",
        id: 25,
        name: "Containment",
        description: "All Operations cards played by the US, for the remainder of this " \
          "turn, receive +1 to their Operations value (to a maximum of 4 Operations per " \
          "card).",
        phase: :early,
        ops: 3,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "CiaCreated",
        id: 26,
        name: "CIA Created",
        description: "The USSR reveals their hand of cards for this turn. The US may use " \
          "the Operations value of this card to conduct Operations.",
        phase: :early,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "UsJapanMutualDefensePact",
        id: 27,
        name: "US/Japan Mutual Defense Pact",
        description: "The US adds sufficient Influence to Japan for Control. The USSR " \
          "cannot make Coup Attempts or Realignment rolls against Japan.",
        phase: :early,
        ops: 4,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "SuezCrisis",
        id: 28,
        name: "Suez Crisis",
        description: "Remove a total of 4 US Influence from France, the United Kingdom and " \
          "Israel (removing no more than 2 Influence per country).",
        phase: :early,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "EastEuropeanUnrest",
        id: 29,
        name: "East European Unrest",
        description: "Early or Mid War: Remove 1 USSR Influence from 3 countries in " \
          "Eastern Europe. Late War: Remove 2 USSR Influence from 3 countries in Eastern " \
          "Europe.",
        phase: :early,
        ops: 3,
        side: US,
      ),
      Card.new(
        ref: "Decolonization",
        id: 30,
        name: "Decolonization",
        description: "Add 1 USSR Influence to each of any 4 countries in Africa and/or " \
          "Southeast Asia.",
        phase: :early,
        ops: 2,
        side: USSR,
      ),
      Card.new(
        ref: "RedScarePurge",
        id: 31,
        name: "Red Scare/Purge",
        description: "All Operations cards played by the opponent, for the remainder of " \
          "this turn, receive -1 to their Operations value (to a minimum value of 1 " \
          "Operations point).",
        phase: :early,
        ops: 4,
        side: nil,
      ),
      Card.new(
        ref: "UnIntervention",
        id: 32,
        name: "UN Intervention",
        description: "Play this card simultaneously with a card containing an opponent’s " \
          "associated Event. The opponent’s associated Event is canceled but you may use " \
          "the Operations value of the opponent’s card to conduct Operations. This Event " \
          "cannot be played during the Headline Phase.",
        phase: :early,
        ops: 1,
        side: nil,
        prevent_in_headline: true,
        needs_opponent_card: true
      ),
      Card.new(
        ref: "DeStalinization",
        id: 33,
        name: "De-Stalinization",
        description: "The USSR may reallocate up to a total of 4 Influence from one or " \
          "more countries to any non-US controlled countries (adding no more than 2 " \
          "Influence per country).",
        phase: :early,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "NuclearTestBan",
        id: 34,
        name: "Nuclear Test Ban",
        description: "The player receives VP equal to the current DEFCON level minus 2 " \
          "then improves the DEFCON level by 2.",
        phase: :early,
        ops: 4,
        side: nil,
      ),
      Card.new(
        ref: "FormosanResolution",
        id: 35,
        name: "Formosan Resolution",
        description: "If this card’s Event is in effect, Taiwan will be treated as a " \
          "Battleground country, for scoring purposes only, if Taiwan is US controlled " \
          "when the Asia Scoring Card is played. This Event is cancelled after the US has " \
          "played the “#6 – The China Card” card.",
        phase: :early,
        ops: 2,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "Defectors",
        id: 103,
        name: "Defectors",
        description: "The US may play this card during the Headline Phase in order to " \
          "cancel the USSR Headline Event (including a scoring card). The canceled card is " \
          "placed into the discard pile. If this card is played by the USSR during its " \
          "action round, the US gains 1 VP.",
        phase: :early,
        ops: 2,
        side: US,
        always_evaluate_first: true # for headlines only
      ),
      Card.new(
        ref: "BrushWar",
        id: 36,
        name: "Brush War",
        description: "The player attacks any country with a stability number of 1 or 2. " \
          "Roll a die and subtract (-1) from the die roll for every adjacent enemy " \
          "controlled country. On a modified die roll of 3-6, the player receives 1 VP and " \
          "replaces all the opponent’s Influence in the target country with their " \
          "Influence. The player adds 3 to its Military Operations Track.",
        phase: :mid,
        ops: 3,
        side: nil,
      ),
      Card.new(
        ref: "CentralAmericaScoring",
        id: 37,
        name: "Central America Scoring",
        description: "Presence: 1; Domination: 3; Control: 5; +1 VP per controlled " \
          "Battleground country in Region; +1 VP per country controlled that is adjacent " \
          "to enemy superpower; MAY NOT BE HELD",
        phase: :mid,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "SoutheastAsiaScoring",
        id: 38,
        name: "Southeast Asia Scoring",
        description: "1 VP each for Control of Burma, Cambodia/Laos, Vietnam, Malaysia, " \
          "Indonesia and the Philippines. 2 VP for Control of Thailand; MAY NOT BE HELD",
        phase: :mid,
        ops: 0,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "ArmsRace",
        id: 39,
        name: "Arms Race",
        description: "Compare each player’s value on the Military Operations Track. If the " \
          "phasing player has a higher value than their opponent on the Military " \
          "Operations Track, that player receives 1 VP. If the phasing player has a higher " \
          "value than their opponent, and has met the “required” amount, on the Military " \
          "Operations Track, that player receives 3 VP instead.",
        phase: :mid,
        ops: 3,
        side: nil,
      ),
      Card.new(
        ref: "CubanMissileCrisis",
        id: 40,
        name: "Cuban Missile Crisis",
        description: "Set the DEFCON level to 2. Any Coup Attempts by your opponent, for " \
          "the remainder of this turn, will result in Global Thermonuclear War. Your " \
          "opponent will lose the game. This card’s Event may be canceled, at any time, if " \
          "the USSR removes 2 Influence from Cuba or the US removes 2 Influence from West " \
          "Germany or Turkey.",
        phase: :mid,
        ops: 3,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "NuclearSubs",
        id: 41,
        name: "Nuclear Subs",
        description: "US Operations used for Coup Attempts in Battleground countries, for " \
          "the remainder of this turn, do not degrade the DEFCON level. This card’s Event " \
          "does not apply to any Event that would affect the DEFCON level (ex. the “#40 – " \
          "Cuban Missile Crisis” Event).",
        phase: :mid,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Quagmire",
        id: 42,
        name: "Quagmire",
        description: "On the US’s next action round, it must discard an Operations card " \
          "with a value of 2 or more and roll 1-4 on a die to cancel this Event. Repeat " \
          "this Event for each US action round until the US successfully rolls 1-4 on a " \
          "die. If the US is unable to discard an Operations card, it must play all of its " \
          "scoring cards and then skip each action round for the rest of the turn.",
        phase: :mid,
        ops: 3,
        side: USSR,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "SaltNegotiations",
        id: 43,
        name: "SALT Negotiations",
        description: "Improve the DEFCON level by 2. For the remainder of the turn, both " \
          "players receive -1 to all Coup Attempt rolls. The player of this card’s Event " \
          "may look through the discard pile, pick any 1 non-scoring card, reveal it to " \
          "their opponent and then place the drawn card into their hand.",
        phase: :mid,
        ops: 3,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "BearTrap",
        id: 44,
        name: "Bear Trap",
        description: "On the USSR’s next action round, it must discard an Operations card " \
          "with a value of 2 or more and roll 1-4 on a die to cancel this Event. Repeat " \
          "this Event for each USSR action round until the USSR successfully rolls 1-4 on " \
          "a die. If the USSR is unable to discard an Operations card, it must play all of " \
          "its scoring cards and then skip each action round for the rest of the turn.",
        phase: :mid,
        ops: 3,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "Summit",
        id: 45,
        name: "Summit",
        description: "Both players roll a die. Each player receives +1 to the die roll for " \
          "each Region (Europe, Asia, etc.) they Dominate or Control. The player with the " \
          "highest modified die roll receives 2 VP and may degrade or improve the DEFCON " \
          "level by 1 (do not reroll ties).",
        phase: :mid,
        ops: 1,
        side: nil,
      ),
      Card.new(
        ref: "HowILearnedToStopWorrying",
        id: 46,
        name: "How I Learned to Stop Worrying",
        description: "Set the DEFCON level to any level desired (1-5). The player adds 5 " \
          "to its Military Operations Track.",
        phase: :mid,
        ops: 2,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Junta",
        id: 47,
        name: "Junta",
        description: "Add 2 Influence to a single country in Central or South America. The " \
          "player may make free Coup Attempts or Realignment rolls in either Central or " \
          "South America using the Operations value of this card.",
        phase: :mid,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "KitchenDebates",
        id: 48,
        name: "Kitchen Debates",
        description: "If the US controls more Battleground countries than the USSR, the US " \
          "player uses this Event to poke their opponent in the chest and receive 2 VP!",
        phase: :mid,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "MissileEnvy",
        id: 49,
        name: "Missile Envy",
        description: "Exchange this card for your opponent’s highest value Operations " \
          "card. If 2 or more cards are tied, opponent chooses. If the exchanged card " \
          "contains an Event applicable to yourself or both players, it occurs " \
          "immediately. If it contains an opponent’s Event, use the Operations value (no " \
          "Event). The opponent must use this card for Operations during their next action " \
          "round.",
        phase: :mid,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "WeWillBuryYou",
        id: 50,
        name: "“We Will Bury You”",
        description: "Degrade the DEFCON level by 1. Unless the #32 UN Intervention card " \
          "is played as an Event on the US’s next action round, the USSR receives 3 VP.",
        phase: :mid,
        ops: 4,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "BrezhnevDoctrine",
        id: 51,
        name: "Brezhnev Doctrine",
        description: "All Operations cards played by the USSR, for the remainder of this " \
          "turn, receive +1 to their Operations value (to a maximum of 4 Operations per " \
          "card).",
        phase: :mid,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "PortugueseEmpireCrumbles",
        id: 52,
        name: "Portuguese Empire Crumbles",
        description: "Add 2 USSR Influence to Angola and the SE African States.",
        phase: :mid,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "SouthAfricanUnrest",
        id: 53,
        name: "South African Unrest",
        description: "USSR either adds 2 Influence in South Africa or adds 1 influence in " \
          "South Africa and 2 Influence in any countries adjacent to South Africa.",
        phase: :mid,
        ops: 2,
        side: USSR,
      ),
      Card.new(
        ref: "Allende",
        id: 54,
        name: "Allende",
        description: "Add 2 USSR Influence to Chile.",
        phase: :mid,
        ops: 1,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "WillyBrandt",
        id: 55,
        name: "Willy Brandt",
        description: "The USSR receives 1 VP and adds 1 Influence to West Germany. This " \
          "Event cancels the effect(s) of the “#21 – NATO” Event for West Germany only. " \
          "This Event is prevented / canceled by the “#96 – Tear Down this Wall” Event.",
        phase: :mid,
        ops: 2,
        side: USSR,
        remove_after_event: true,
        display_after_event: true,
        prevented_by: "TearDownThisWall"
      ),
      Card.new(
        ref: "MuslimRevolution",
        id: 56,
        name: "Muslim Revolution",
        description: "Remove all US Influence from 2 of the following countries: Sudan, " \
          "Iran, Iraq, Egypt, Libya, Saudi Arabia, Syria, Jordan.",
        phase: :mid,
        ops: 4,
        side: USSR,
      ),
      Card.new(
        ref: "AbmTreaty",
        id: 57,
        name: "ABM Treaty",
        description: "Improve the DEFCON level by 1 and then conduct Operations using the " \
          "Operations value of this card.",
        phase: :mid,
        ops: 4,
        side: nil,
      ),
      Card.new(
        ref: "CulturalRevolution",
        id: 58,
        name: "Cultural Revolution",
        description: "If the US has the “#6 – The China Card” card, the US must give the " \
          "card to the USSR (face up and available to be played). If the USSR already has " \
          "“#6 – The China Card” card, the USSR receives 1 VP.",
        phase: :mid,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "FlowerPower",
        id: 59,
        name: "Flower Power",
        description: "The USSR receives 2 VP for every US played “War” card (Arab-Israeli " \
          "War, Korean War, Brush War, Indo-Pakistani War, Iran-Iraq War), used for " \
          "Operations or an Event, after this card is played. This Event is prevented / " \
          "canceled by the “#97 – ‘An Evil Empire’” Event.",
        phase: :mid,
        ops: 4,
        side: USSR,
        remove_after_event: true,
        display_after_event: true,
        prevented_by: "AnEvilEmpire"
      ),
      Card.new(
        ref: "U2Incident",
        id: 60,
        name: "U2 Incident",
        description: "The USSR receives 1 VP. If the “#32 – UN Intervention” Event is " \
          "played later this turn, either by the US or the USSR, the USSR receives an " \
          "additional 1 VP.",
        phase: :mid,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Opec",
        id: 61,
        name: "OPEC",
        description: "The USSR receives 1 VP for Control of each of the following " \
          "countries: Egypt, Iran, Libya, Saudi Arabia, Iraq, Gulf States, Venezuela. This " \
          "Event cannot be used after the “#86 – North Sea Oil” Event has been played.",
        phase: :mid,
        ops: 3,
        side: USSR,
        prevented_by: "NorthSeaOil",
      ),
      Card.new(
        ref: "LoneGunman",
        id: 62,
        name: "“Lone Gunman”",
        description: "The US reveals their hand of cards. The USSR may use the Operations " \
          "value of this card to conduct Operations.",
        phase: :mid,
        ops: 1,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "ColonialRearGuards",
        id: 63,
        name: "Colonial Rear Guards",
        description: "Add 1 US Influence to each of any 4 countries in Africa and/or " \
          "Southeast Asia.",
        phase: :mid,
        ops: 2,
        side: US,
      ),
      Card.new(
        ref: "PanamaCanalReturned",
        id: 64,
        name: "Panama Canal Returned",
        description: "Add 1 US Influence to Panama, Costa Rica and Venezuela.",
        phase: :mid,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "CampDavidAccords",
        id: 65,
        name: "Camp David Accords",
        description: "The US receives 1 VP and adds 1 Influence to Israel, Jordan and " \
          "Egypt. This Event prevents the “#13 – Arab-Israeli War” card from being played " \
          "as an Event.",
        phase: :mid,
        ops: 2,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "PuppetGovernments",
        id: 66,
        name: "Puppet Governments",
        description: "The US may add 1 Influence to 3 countries that do not contain " \
          "Influence from either the US or USSR.",
        phase: :mid,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "GrainSalesToSoviets",
        id: 67,
        name: "Grain Sales to Soviets",
        description: "The US randomly selects 1 card from the USSR’s hand (if available). " \
          "The US must either play the card or return it to the USSR. If the card is " \
          "returned, or the USSR has no cards, the US may use the Operations value of this " \
          "card to conduct Operations.",
        phase: :mid,
        ops: 2,
        side: US,
      ),
      Card.new(
        ref: "JohnPaulIiElectedPope",
        id: 68,
        name: "John Paul II Elected Pope",
        description: "Remove 2 USSR Influence from Poland and add 1 US Influence to " \
          "Poland. This Event allows the “#101 – Solidarity” card to be played as an Event.",
        phase: :mid,
        ops: 2,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "LatinAmericanDeathSquads",
        id: 69,
        name: "Latin American Death Squads",
        description: "All of the phasing player’s Coup Attempts in Central and South " \
          "America, for the remainder of this turn, receive +1 to their die roll. All of " \
          "the opponent’s Coup Attempts in Central and South America, for the remainder of " \
          "this turn, receive -1 to their die roll.",
        phase: :mid,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "OasFounded",
        id: 70,
        name: "OAS Founded",
        description: "Add a total of 2 US Influence to any countries in Central or South " \
          "America.",
        phase: :mid,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "NixonPlaysTheChinaCard",
        id: 71,
        name: "Nixon Plays the China Card",
        description: "If the USSR has the “#6 – The China Card” card, the USSR must give " \
          "the card to the US (face down and unavailable for immediate play). If the US " \
          "already has the “#6 – The China Card” card, the US receives 2 VP.",
        phase: :mid,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "SadatExpelsSoviets",
        id: 72,
        name: "Sadat Expels Soviets",
        description: "Remove all USSR Influence from Egypt and add 1 US Influence to Egypt.",
        phase: :mid,
        ops: 1,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "ShuttleDiplomacy",
        id: 73,
        name: "Shuttle Diplomacy",
        description: "If this card’s Event is in effect, subtract (-1) a Battleground " \
          "country from the USSR total and then discard this card during the next scoring " \
          "of the Middle East or Asia (which ever comes first).",
        phase: :mid,
        ops: 3,
        side: US,
        display_after_event: true
      ),
      Card.new(
        ref: "TheVoiceOfAmerica",
        id: 74,
        name: "The Voice of America",
        description: "Remove 4 USSR Influence from any countries NOT in Europe (removing " \
          "no more than 2 Influence per country).",
        phase: :mid,
        ops: 2,
        side: US,
      ),
      Card.new(
        ref: "LiberationTheology",
        id: 75,
        name: "Liberation Theology",
        description: "Add a total of 3 USSR Influence to any countries in Central America " \
          "(adding no more than 2 Influence per country).",
        phase: :mid,
        ops: 2,
        side: USSR,
      ),
      Card.new(
        ref: "UssuriRiverSkirmish",
        id: 76,
        name: "Ussuri River Skirmish",
        description: "If the USSR has the “#6 – The China Card” card, the USSR must give " \
          "the card to the US (face up and available for play). If the US already has the " \
          "“#6 – The China Card” card, add a total of 4 US Influence to any countries in " \
          "Asia (adding no more than 2 Influence per country).",
        phase: :mid,
        ops: 3,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "AskNotWhatYourCountry",
        id: 77,
        name: "“Ask Not What Your Country…”",
        description: "The US may discard up to their entire hand of cards (including " \
          "scoring cards) to the discard pile and draw replacements from the draw pile. " \
          "The number of cards to be discarded must be decided before drawing any " \
          "replacement cards from the draw pile.",
        phase: :mid,
        ops: 3,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "AllianceForProgress",
        id: 78,
        name: "Alliance for Progress",
        description: "The US receives 1 VP for each US controlled Battleground country in " \
          "Central and South America.",
        phase: :mid,
        ops: 3,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "AfricaScoring",
        id: 79,
        name: "Africa Scoring",
        description: "Presence: 1; Domination: 4; Control: 6; +1 VP per controlled " \
          "Battleground country in Region; MAY NOT BE HELD",
        phase: :mid,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "OneSmallStep",
        id: 80,
        name: "“One Small Step…”",
        description: "If you are behind on the Space Race Track, the player uses this " \
          "Event to move their marker 2 spaces forward on the Space Race Track. The player " \
          "receives VP only from the final space moved into.",
        phase: :mid,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "SouthAmericaScoring",
        id: 81,
        name: "South America Scoring",
        description: "Presence: 2; Domination: 5; Control: 6; +1 VP per controlled " \
          "Battleground country in Region; MAY NOT BE HELD",
        phase: :mid,
        ops: 0,
        side: nil,
      ),
      Card.new(
        ref: "IranianHostageCrisis",
        id: 82,
        name: "Iranian Hostage Crisis",
        description: "Remove all US Influence and add 2 USSR Influence to Iran. This " \
          "card’s Event requires the US to discard 2 cards, instead of 1 card, if the “#92 " \
          "– Terrorism” Event is played.",
        phase: :late,
        ops: 3,
        side: USSR,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "TheIronLady",
        id: 83,
        name: "The Iron Lady",
        description: "Add 1 USSR Influence to Argentina and remove all USSR Influence from " \
          "the United Kingdom. The US receives 1 VP. This Event prevents the “#7 – " \
          "Socialist Governments” card from being played as an Event.",
        phase: :late,
        ops: 3,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "ReaganBombsLibya",
        id: 84,
        name: "Reagan Bombs Libya",
        description: "The US receives 1 VP for every 2 USSR Influence in Libya.",
        phase: :late,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "StarWars",
        id: 85,
        name: "Star Wars",
        description: "If the US is ahead on the Space Race Track, the US player uses this " \
          "Event to look through the discard pile, pick any 1 non-scoring card and play it " \
          "immediately as an Event.",
        phase: :late,
        ops: 2,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "NorthSeaOil",
        id: 86,
        name: "North Sea Oil",
        description: "The US may play 8 cards (in 8 action rounds) for this turn only. " \
          "This Event prevents the “#61 – OPEC” card from being played as an Event.",
        phase: :late,
        ops: 3,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "TheReformer",
        id: 87,
        name: "The Reformer",
        description: "Add 4 USSR Influence to Europe (adding no more than 2 Influence per " \
          "country). If the USSR is ahead of the US in VP, 6 Influence may be added to " \
          "Europe instead. The USSR may no longer make Coup Attempts in Europe.",
        phase: :late,
        ops: 3,
        side: USSR,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "MarineBarracksBombing",
        id: 88,
        name: "Marine Barracks Bombing",
        description: "Remove all US Influence in Lebanon and remove a total of 2 US " \
          "Influence from any countries in the Middle East.",
        phase: :late,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "SovietsShootDownKal007",
        id: 89,
        name: "Soviets Shoot Down KAL-007",
        description: "Degrade the DEFCON level by 1 and the US receives 2 VP. The US may " \
          "place influence or make Realignment rolls, using this card, if South Korea is " \
          "US controlled.",
        phase: :late,
        ops: 4,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Glasnost",
        id: 90,
        name: "Glasnost",
        description: "Improve the DEFCON level by 1 and the USSR receives 2 VP. The USSR " \
          "may make Realignment rolls or add Influence, using this card, if the “#87 – The " \
          "Reformer” Event has already been played.",
        phase: :late,
        ops: 4,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "OrtegaElectedInNicaragua",
        id: 91,
        name: "Ortega Elected in Nicaragua",
        description: "Remove all US Influence from Nicaragua. The USSR may make a free " \
          "Coup Attempt, using this card’s Operations value, in a country adjacent to " \
          "Nicaragua.",
        phase: :late,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Terrorism",
        id: 92,
        name: "Terrorism",
        description: "The player’s opponent must randomly discard 1 card from their hand. " \
          "If the “#82 – Iranian Hostage Crisis” Event has already been played, a US " \
          "player (if applicable) must randomly discard 2 cards from their hand.",
        phase: :late,
        ops: 2,
        side: nil,
      ),
      Card.new(
        ref: "IranContraScandal",
        id: 93,
        name: "Iran-Contra Scandal",
        description: "All US Realignment rolls, for the remainder of this turn, receive -1 " \
          "to their die roll.",
        phase: :late,
        ops: 2,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Chernobyl",
        id: 94,
        name: "Chernobyl",
        description: "The US must designate a single Region (Europe, Asia, etc.) that, for " \
          "the remainder of the turn, the USSR cannot add Influence to using Operations " \
          "points.",
        phase: :late,
        ops: 3,
        side: US,
        remove_after_event: true,
      ),
      Card.new(
        ref: "LatinAmericanDebtCrisis",
        id: 95,
        name: "Latin American Debt Crisis",
        description: "The US must immediately discard a card with an Operations value of 3 " \
          "or more or the USSR may double the amount of USSR Influence in 2 countries in " \
          "South America.",
        phase: :late,
        ops: 2,
        side: USSR,
      ),
      Card.new(
        ref: "TearDownThisWall",
        id: 96,
        name: "Tear Down this Wall",
        description: "Add 3 US Influence to East Germany. The US may make free Coup " \
          "Attempts or Realignment rolls in Europe using the Operations value of this " \
          "card. This Event prevents / cancels the effect(s) of the “#55 – Willy Brandt” " \
          "Event.",
        phase: :late,
        ops: 3,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "AnEvilEmpire",
        id: 97,
        name: "“An Evil Empire”",
        description: "The US receives 1 VP. This Event prevents / cancels the effect(s) of " \
          "the “#59 – Flower Power” Event.",
        phase: :late,
        ops: 3,
        side: US,
        remove_after_event: true,
        display_after_event: true
      ),
      Card.new(
        ref: "AldrichAmesRemix",
        id: 98,
        name: "Aldrich Ames Remix",
        description: "The US reveals their hand of cards, face-up, for the remainder of " \
          "the turn and the USSR discards a card from the US hand.",
        phase: :late,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "PershingIiDeployed",
        id: 99,
        name: "Pershing II Deployed",
        description: "USSR gains 1 VP. Remove 1 US influence from up to three countries in " \
          "Western Europe.",
        phase: :late,
        ops: 3,
        side: USSR,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Wargames",
        id: 100,
        name: "Wargames",
        description: "If the DEFCON level is 2, the player may immediately end the game " \
          "after giving their opponent 6 VP. How about a nice game of chess?",
        phase: :late,
        ops: 4,
        side: nil,
        remove_after_event: true,
      ),
      Card.new(
        ref: "Solidarity",
        id: 101,
        name: "Solidarity",
        description: "Add 3 US Influence to Poland. This card requires prior play of the " \
          "“#68 – John Paul II Elected Pope” Event in order to be played as an Event.",
        phase: :late,
        ops: 2,
        side: US,
        remove_after_event: true,
        needs_event: %w(JohnPaulIiElectedPope),
      ),
      Card.new(
        ref: "IranIraqWar",
        id: 102,
        name: "Iran-Iraq War",
        description: "Iran invades Iraq or vice versa (player’s choice). Roll a die and " \
          "subtract (-1) from the die roll for every enemy controlled country adjacent to " \
          "the target of the invasion (Iran or Iraq). On a modified die roll of 4-6, the " \
          "player receives 2 VP and replaces all the opponent’s Influence in the target " \
          "country with their Influence. The player adds 2 to its Military Operations " \
          "Track.",
        phase: :late,
        ops: 2,
        side: nil,
        remove_after_event: true,
      )
    ]
  end
end


