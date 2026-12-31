## Rulings

This file tracks all rulings that require solutions to edge cases that have
been resolved by using means other than the rule book alone.

These sources are canonical. If they disagree, then the first one wins:

 1. The rulebook for the 20th Anniversary Hall of Fame Edition, from 2026
 2. The rulebook for the Deluxe Edition
 3. FAQ v5
 4. The [TS Convention](https://unitedfriendseu.wordpress.com/ts-convention/), which
    are the rules used by a tournament

Other rulings are generally sourced from discussion boards. Each ruling has a
number that can be referenced from the source code, as well as a URL where
the initial discussion and conclusion can be found. A ruling should also be
marked as official if the ruling was resolved by the game author or some other
official authority.

### Ruling #1 - Truman Doctrine: 'Uncontrolled' means uncontrolled by both players (Defacto by majority)

When playing the Truman Doctrine, the reference to an uncontrolled country means
uncontrolled by both players, not just the opponent.

[source](http://boardgamegeek.com/thread/820285/truman-doctrine-clarification)

### Ruling #2 - When playing an opponent-event card, the player must always play the card for the event *and* operations (Official)

#### Resolving comment

> "Thanks to Joe L for bringing this thread to my attention.
> 
> The intended way is the standard way the game has been played: that cards with the opponent's associated Event may not be played purely as events. Instead they must be played as operations, with the opponent's event occurring as per 5.2.
> 
> Thus 7.1 should read: "A player may play a card as an Event instead of Operations if that card has an Event associated with his or her own superpower, or with both superpowers. The event then takes effect as directed by the card’s text."

#### Thus resolved as

When a player plays an opponent's card - it must be played with operations also
occurring. The card cannot be played for the purpose of playing the opponent's 
event only.

[source](http://boardgamegeek.com/thread/721728/playing-opponents-event-card/page/2)

Resolved by: Anand Gupta

### Ruling #3 - Incorrectly marked Optional Cards (Official)

The optional add-on cards have incorrect duplicates -- the following URL has the correct versions of the cards to use:

[PDF of correct cards](http://www.gmtgames.com/nnts/3-TScards.pdf)

### Ruling #4 - Clarification concerning influence placement after USSR play of 'Iron Lady'

Per Rule 6.1.1, influence can only be placed with or adjacent to influence markers that the player had in place at the beginning of their own Action Round.

**Example**:

USSR plays a US event card, Iron Lady. They opt for the event to go first. The event places one USSR influence into Argentina. Before this, the USSR had no influence in all of South America.

The USSR player, for the final piece of their Action Round decides the operation will be influence placement. At this point it is illegal per 6.1.1 (*"all markers must be placed with, or adjacent to, friendly markers that were in place at the start of the phasing player’s Action Round"*) for the USSR to place their influence into or around Argentina as these markers were not present at the start of the USSR Action Round.

#### Thus resolved as

> "Rules clarification: you may not trigger The Iron Lady, then play influence adjacent to Argentina if you did not previously have access to those countries.  This is because the influence placement rules restrict you to placing influence in countries adjacent to your existing influence at the beginning of the Action Round."

[source](http://twilightstrategy.com/2012/12/03/the-iron-lady/)

### Ruling #4 - Clarification of what value Latin American Death Squads affects

Latin American Death Squads reduces the die roll only. Therefore, military ops is not affected.

<http://boardgamegeek.com/thread/312922/latin-american-death-squads>
<http://boardgamegeek.com/thread/502456/latin-american-death-squads-re-req-mil-ops>
<http://boardgamegeek.com/thread/226721/latin-american-death-squads>

#### Thus Resolved As

> "All of the phasing player’s Coup Attempts in Central and South America, for the remainder of this turn, receive +1 to their die roll. All of the opponent’s Coup Attempts in Central and South America, for the remainder of this turn, receive -1 to their die roll."

Source: [modified card description](http://twilightstrategy.com/card-list/)

### UNKNOWN: Ruling #4a - Rules for reducing die rolls

Given the scenario of two -1 die roll modifiers being in effect (SALT + Latin American Death Squads):

Is there a lower bound that a die roll can be modified down to?

What is the resolved value of a die roll of one?

one? zero? or negative one (-1)?

#### No official ruling found

Will assume that there is no lower bound, so the resolved value is negative one
(-1). None of the cards state a limit, unlike Red Scare/Purge.

This never gives an odd result, as a coup with a low enough roll only fails. For
example, a coup using 4 ops in Nicaragua, which has a stability of 1:

| Roll | Modifiers    | Result            |
|------|--------------|-------------------|
| 1    | none         | 4 + 1 - 2 = 3     |
| 1    | -1           | 4 + 0 - 2 = 2     |
| 1    | -1 and -1    | 4 - 1 - 2 = 1     |

Will also assume that the effect accumulates if Latin American Death Squads is
played more than once in a turn, as with Red Scare/Purge.

### Ruling #5 - Preventing Play of China Card if a Scoring Card Must Be Played

Per Rule 9.5(2), The China Card cannot be played if it would prevent play of a Scoring Card. Given the scenario of a USSR player holding Five Year Plan and a scoring card in their last Action Round (with the intent to discard the scoring card via 5YP event), play of The China Card could be considered illegal.

#### Thus Resolved As:

The China Card can be played in the above scenario, as the spirit of the rules suggests The China Card cannot be used an excuse to hold a scoring card between Action Rounds. This means the rule does not need to be enforced seperately, as existing rule implementations[1] make this point moot.

Source: <http://boardgamegeek.com/thread/952786/quick-q-re-china-card>

[1] Rule implementations being:

 * China Card exists outside of the player's hand.
 * Checking for players holding scoring cards after the end of an Action Round.

### Ruling #6 - Card events that allow the player to play N ops for operations may not use them on Space Race

References:

<http://boardgamegeek.com/thread/940326/spacing-abm-treaty-during-headline-need-a-ruling>

FAQ Section 6.4:

> With the exception of events that advance the player on the Space Race
Track, players must play a card in order to advance on the space race and
may not use ops generated by events to do so.

### Ruling #7 - Checking for a held scoring card should occur before checking Military Ops status

References:

<http://boardgamegeek.com/article/12971360#12971360>

Somewhat controversial, but ruled by creator:

#### Thus Resolved As:

Phase E (Check Military Operations Status) and Phase F (Reveal Held Card)
should swap places in the sequence of play, becoming Phase E
(Reveal Held Card) and Phase F (Check Military Operations Status).

Phase E (Reveal Held Card) is no longer a tournament rule, so is not optional.
It should only reveal whether a held card is a scoring card, not which card it
is.

A player who reaches 20 VP during the action rounds wins, even if they have a
scoring card in their hand that they could no longer have played:

> "The USSR player is correct; the scoring card is not deemed "held" until after action rounds are over, and by then he has already won."

### Ruling #8 - Defectors drawn by Five Year Plan in a USSR Action Round awards the US 1 VP

Defectors awards the US 1 VP if it is played by the USSR during a USSR Action
Round. If the USSR plays Five Year Plan in their own Action Round, and it draws
Defectors, then Defectors has been drawn from the hand, and not played as such.

References:

<https://boardgamegeek.com/thread/1348029/defectors-plus-five-year-plan-question-bis>

#### Thus Resolved As:

The US is awarded 1 VP. Five Year Plan causes the US event to occur immediately,
with the same effect as if the USSR had played Defectors.

### Ruling #9 - Flower Power doesn't apply if the event of the war card is cancelled (Official)

Camp David Accords prevents the event of Arab-Israeli War, but the US can still
play it for operations. Does the USSR gain 2 VP from Flower Power?

References:

<https://boardgamegeek.com/thread/478178/flower-power-and-camp-david>

#### Thus Resolved As:

> "The USSR player gets 2VP when the US player plays a war event for operations or for the event, unless the event portion would have been canceled by another effect, even an earlier-played one (like Camp David)."

This also applies to a war card that the US plays with UN Intervention, as that
cancels its event.

### Ruling #10 - CIA Created and Lone Gunman only reveal a hand once (Official)

Does the hand stay revealed for the rest of the turn? What happens if the player
gains new cards later in the turn?

References:

Official FAQ, card 26 (CIA Created)

#### Thus Resolved As:

> "The effect of the card is not ongoing. The USSR only needs to reveal his hand at the time the CIA CREATED card is played."

The FAQ also says that both cards work in the same way:

> "This card and Lone Gunman (# 62) both work in the same manner."

This doesn't apply to Aldrich Ames Remix. Its card text keeps the US hand revealed
for the rest of the turn.

### Ruling #11 - Missile Envy has to be used as soon as the player is able to (Official)

Missile Envy has to be used for operations in the opponent's next action round. What
if they aren't able to?

References:

 * The TS Convention
 * FAQ v5, cards 49 and 50 (Missile Envy and We Will Bury You)

#### Thus Resolved As:

> "If a player is not able to play Missile Envy in his next turn (BearTrap/Quagmire/Red Scare/Purge combination or he’s obliged to play a scoring card), he has to play Missile Envy as soon as he’s able to (not in the headline though)."

Being in Bear Trap or Quagmire isn't enough to prevent it, as the player can use it as
their discard:

> "A player under Bear trap/Quagmire who has had Missile Envy played against him MUST use it as the next discard if its value has not been degraded by Red Scare/Purge."

If its value is too low for that, then they discard another card, and still have to use
Missile Envy as soon as they can. That is as a discard if they are still trapped, or for
operations if they have escaped.

An earlier version of this ruling said that a trapped player is free to choose, so older
discussions may say the same.

### Ruling #12 - An adjacent superpower counts as a controlled neighbor in a war (Official)

The die roll for a war is reduced by one for every adjacent country that the opponent
controls. Does that include the opponent's superpower?

This only matters for Brush War, when the USSR invades Mexico or the US invades
Afghanistan. None of the other wars can happen next to a superpower.

References:

 * Rule 2.1.5, in both rulebooks
 * FAQ v5, card 36 (Brush War)

#### Thus Resolved As:

It counts, so the roll is reduced by one. The FAQ says that this reverses an earlier
ruling, so older discussions may say otherwise.

### Ruling #13 - Every realignment roll from Junta is in the same region (Official)

Junta allows a free coup or realignment rolls in Central or South America. Can the
player make one roll in each?

References:

FAQ v5, card 47 (Junta)

#### Thus Resolved As:

No, all of the rolls have to be in the same region. It doesn't have to be the region
where the influence was placed.

### Ruling #14 - Every Operations point has to be used (Official)

Can a player stop placing influence or making realignment rolls while they still have
points left?

References:

Rule 6.0 in the 2026 rulebook

#### Thus Resolved As:

> "When a card is played for Operations points, the player must use all of the Operations points on one of these options."

They can't stop until every point is used, or there is nothing left that they can do.
For example, one point isn't enough to place influence in a country that the opponent
controls.

This also applies to:

 * Operations given by an event. The player can turn them down if the event says "may",
   but can't stop half way.
 * The bonus for using every point in a region, such as with The China Card. Once the
   card's own points are used there, it is worth one more, and that has to be used too.

## Pending Rulings

*Items that need a ruling.*

When in an active Bear Trap/Quagmire, the trapped player "may only play
scoring cards". If the player has one card left, which is a scoring card, and
has two action rounds remaining, does the player have to play the scoring card
ASAP, or can the player withhold it until the next AR?

Will assume that the player *must* play the scoring card ASAP, as a player
cannot forgo the playing of a card per Section 5.0.

### UN Intervention, and the events that depend on it

The rules don't say how these events affect each other in every case. These are
the assumptions that have been made.

#### UN Intervention

 * It can't be played for the event unless the player also has a card with their
   opponent's event. It can still be played for operations.
 * The operations value of the opponent's card can be used to place influence, or
   for a coup or realignment rolls. It can't be used for the space race, following
   Ruling #6.
 * Using the operations is optional, as the card says "may". The opponent's card
   is still discarded.
 * The opponent's card is always discarded, even if it would be removed after its
   event. The event was cancelled, so never happened.

#### Flower Power

 * The USSR gains 2 VP as the US plays the war card, before its event or
   operations. This matters when either player is close to 20 VP.
 * The USSR only gains 2 VP once for each war card, even if it is played for both
   the event and operations.
 * If An Evil Empire is in effect when the US plays Flower Power for operations,
   then its event does nothing. It is discarded instead of removed.

#### U2 Incident

 * The additional 1 VP is only awarded once, no matter how many times UN
   Intervention is played later in the turn.

#### We Will Bury You

 * The "next round" is the next action round that the US has. That can be an extra
   action round, or the first of the next turn. A headline is not a round.
 * The USSR gains 3 VP as the US plays a card in that round, before anything else
   happens, or when the US passes. Any VP that the US gains before that round is
   awarded as normal.
 * If the card is an event that could bring up another card, such as Star Wars, then
   UN Intervention can still be played in that round. The USSR only gains 3 VP once
   another card is played, or the round is over.
 * If the US doesn't have another action round before the end of the game, then the
   3 VP are never awarded.
 * Only the US can stop it by playing UN Intervention. It makes no difference if
   the USSR does.

### Grain Sales to Soviets, Star Wars and Missile Envy

These all play a card in an unusual way, sometimes in the opponent's action round.
Where there is a rule or ruling to follow, it is mentioned. The rest are
assumptions.

#### Playing an event out of turn

 * When the USSR plays Grain Sales to Soviets or Star Wars, the US can end up
   playing an event in a USSR action round. The US is the player for everything
   that the event does. The USSR is still the phasing player, so it loses the game
   if DEFCON reaches 1.
 * Flower Power applies to a war card that the US plays because of any of these. The
   exception is when Missile Envy gives the US a USSR war card. Its event doesn't
   happen, so see Ruling #9.
 * UN Intervention counts for U2 Incident, as long as it is played for the event. It
   also stops We Will Bury You if this happens in the next US action round.
 * Defectors works in the same way as when it is drawn by Five Year Plan. The US
   gains 1 VP in a USSR action round, see Ruling #8. In the headline phase, it
   cancels the USSR headline if that hasn't happened yet.

#### Grain Sales to Soviets

 * The US plays the card following all of the normal rules. If it is a USSR card
   played for operations, then its event also happens. It can be used for the space
   race, which counts towards the number of attempts the US has each turn.
 * If UN Intervention is drawn, then it can be played for the event with a USSR card
   from the US hand.
 * If a USSR card is drawn, then the US can play UN Intervention from their own hand
   with it (FAQ v5, card 32). It has to be used with the drawn card, not another one
   from their hand.
 * Neither is possible during the headline phase.
 * If the card is returned, or the USSR has none, then the operations of Grain Sales
   to Soviets can't be used for the space race. See Ruling #6.

#### Star Wars

 * The US has to be strictly ahead on the space race. Otherwise the event doesn't
   happen, and the card is discarded instead of removed.
 * The US has to choose a card if there is one, which can be a USSR event. If there
   isn't one, then Star Wars is still removed.
 * UN Intervention can't be chosen during the headline phase, or if the US doesn't
   have a card with a USSR event to play with it.
 * An event that is prevented can't be chosen, such as NATO before Marshall Plan or
   Warsaw Pact Formed. This includes USSR events, such as OPEC after North Sea Oil.
 * The chosen card is removed or discarded as usual, once its event has happened.

#### Missile Envy

 * The highest value card is decided after applying the opponent's modifiers, see
   7.4.2. For example, if Containment is in effect then the US can choose between a
   card worth 3 and a card worth 4.
 * The opponent only has a choice when there is a tie.
 * Scoring cards are not Operations cards. If the opponent has nothing else, then
   nothing happens, and Missile Envy is discarded.
 * If the event of the exchanged card is prevented, such as NATO, then nothing
   happens. It can't be used for operations instead.
 * If the exchanged card has the opponent's event, then its operations can't be used
   for the space race. See Ruling #6. As with other free moves, the player doesn't
   have to use them.
 * Nor can the exchanged card be used for the event if it is UN Intervention, and it
   is the headline phase, or the player has no card to go with it. Nothing happens.
 * The opponent can use Missile Envy for the space race in their next action round,
   as that is a normal card play. They can't use it as a headline instead.
 * They no longer have to use it if it leaves their hand first, for example because
   of Terrorism.
 * They can't be forced to hold a scoring card, per rule 10.1.5. If there is no
   other time to play one, then they can play it instead of Missile Envy. They still
   have to use Missile Envy in the round after that, even if it is in the next turn.
 * An extra action round counts as the next one. They can still pass, but if they
   play a card then it has to be Missile Envy. If they pass, then they have to use it
   in the round after that.
 * If they aren't able to use it in that round, then they have to use it as soon as they
   can. See Ruling #11, which also covers Bear Trap and Quagmire.

### Bear Trap and Quagmire

These work in the same way, for different players. The assumptions are:

 * The value of the discarded card is decided after applying modifiers, see 7.4.2.
   For example, Red Scare/Purge can make a card worth 2 too small.
 * The discarded card isn't played, so its event doesn't happen, and Flower Power
   doesn't apply to it. The China Card can't be discarded.
 * The player is only trapped in their own action rounds. They can still choose a
   headline, and use a card or operations because of an event in the opponent's
   action round.
 * It is still an action round, so We Will Bury You applies if the US is trapped.
 * Whether the player is out of appropriate cards is decided every action round. If
   they gain another card later in the turn, then they have to discard it.
 * If they are out of appropriate cards, then they have to play a scoring card as soon
   as they can, as above. If they don't have one, then they pass.
 * They can't be forced to hold a scoring card, per rule 10.1.5. If every action round
   that is left is needed for one, then they can play it instead of discarding. They
   don't roll, so are still trapped.
 * They can pass an extra action round. Otherwise, it is the same as any other.

### Cuban Missile Crisis

 * The opponent loses the game as soon as they attempt a coup, before any roll. It
   doesn't matter whose action round it is, or if the coup would have lowered DEFCON
   to 1. For example, if the US plays Lone Gunman and the USSR uses it for a coup, then
   the USSR loses.
 * It applies to every coup, including free ones, such as from Junta or Tear Down This
   Wall.
 * Nuclear Subs doesn't protect the US. That is what "Does not affect Cuban Missile
   Crisis" means.
 * The opponent can cancel it whenever the game is waiting for them to do something.
   That includes after they choose to attempt a coup, but before they choose the
   country. It isn't a move, so they still have to do what the game was waiting for.
   They can't interrupt the player.
 * Both influence have to be removed from the same country. The US can't remove one
   each from West Germany and Turkey.
 * The opponent has to choose to remove the influence. It isn't cancelled if an event
   removes it, such as The Voice of America.

