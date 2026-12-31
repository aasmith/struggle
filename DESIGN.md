# Architecture

TODO DOC Explain the engine

The game is expressed in terms of **Instructions** and **Arbitrators**.

**Instructions** are a representation of how to mutate game state to convey
a particular action; such as discarding a card, advancing a turn marker,
and so on.

**Arbitrators** are consumers of user input (essentially an Instruction).
An arbitrator decides if the provided input is valid given the current
state of the game. If the input is valid, then the Instruction is executed
within the context of the game, and the Arbitrator updates its internal
state to reflect this. Arbitrators may arbitrate over several inputs before
being satisfied.

As arbitrators exist in order to manage input, they serve a key role in
controlling interaction with the game. Such roles include: enforcing the
placement of influence within specified parameters (i.e.  USSR to place 4
USSR influence in Eastern Europe); coups; realignments; etc.

### Moves

A `Move` is a player's decision, which wraps an instruction. Both can have a player, as
they mean different things. The player of the move is the one who made the decision,
and the player of the instruction is the one it happens to. These are nearly always
the same, so the instruction doesn't have to say. The exception is Aldrich Ames Remix,
where the USSR chooses a card for the US to discard.

An instruction can't rely on the move for this, as the game also carries out
instructions that aren't part of one.

## Events That Stay in Effect

An event that changes something later on provides a **modifier** when it is placed
in effect, either until it is cancelled or for the rest of the turn. Other code asks
for every modifier of a certain type when it needs them, and never for a specific
event. For example, `Instructions::Coup` asks for each `CoupModifier` that affects
the player.

Some modifiers change a value, such as `OpsModifier` and `ScoringModifier`. Others
limit what a player can do, such as `CardRestriction` and `CountryProtection`, or do
something when a card is played, such as `CardPlayReaction`.

**Prevented events** are worked out from the cards. NATO can't happen until after
Marshall Plan or Warsaw Pact Formed, and OPEC can't happen once North Sea Oil has. The
card that is affected names the other events, using `needs_event` or `prevented_by`,
and `PreventedEvents` checks if they are in effect.

A player can't choose to play a prevented event, but it can still come up, such as when
their opponent plays the card for operations. `PlayCard` then discards the card, and
nothing else happens.

## Card Disposal

Card disposal is a more complex topic than it initially appears.

When the card is played, it is set to the current card. This is useful for
display purposes.

**Playing opponent card for event, then operations**. The event will execute
and terminate with an instruction to discard, remove or limbo the card.
This will occur, but the card will still be the current card.
Discard/Remove/Limbo does not clear the current card attribute.

Operations is then played. No disposal event is triggered by operations.

The action round ends, and the `DisposeCurrentCard` instruction is fired.
This will clear out the current card attribute, and attempt to discard the
card.  The Discard/Remove/Limbo instructions will not do anything if the
card already exists in any of the three piles (it is almost certain it
will exist in one of the piles, given the event execution).

**Playing opponent card for operations, then event**. Swap the first two
paragraphs in the preceding explanation.

**Playing own/neutral card for operations**. No disposal occurs as a result
of operations. Disposal and therefore a discard, occurs at the end of the
action round.

**Playing own/neutral card for event**. The event disposes of the card.
The end-of-action-round disposal does no more than clear the current card
attribute.

**Note:** the term 'discard' when applied to The China Card can be read
as 'surrendered to the opponent' instead.

## Resolution of Points

There are two types of numeric value resolution in Twilight Struggle.

One involves evaluating the **operation points** value of a given card.
This affects the card for **all operations**; be it determining entry
requirements for space race, military ops for coups, placement of influence,
etc.

The other resolution involves determining the final total of a die roll.
Its targeting is applied by player, operation type and geography.

Modifiers can be cumulative.

## Operation Points

Types of events that change operation points:

#### Unconditional: +1/-1 to a maximum/minimum amount

 * Red Scare/Purge
 * Containment
 * Brezhnev Doctrine

#### Conditional: +1 when all points are spent in a particular location

 * Vietnam Revolts
 * China Card

#### Order of resolution

When multiple modifiers are in effect, order of resolution is also important.
The rules (7.4) say to apply them in aggregate, but each limit only applies to
the cards that state it:

 1. Add all of the unconditional modifiers to the value of the card.
 2. Limit that to a maximum of 4, as stated by Containment and Brezhnev
    Doctrine.
 3. Add the conditional modifiers. These have no limit.
 4. Apply a minimum of 1, as stated by Red Scare/Purge.

For cards played for operations in SE Asia:

| Card  | Modifiers                          | Value | Why               |
|-------|------------------------------------|-------|-------------------|
| 4 ops | Brezhnev Doctrine, Red Scare       | 4     | 4 + 1 - 1         |
| 4 ops | Brezhnev Doctrine, Vietnam Revolts | 5     | 4 + 1 (max 4) + 1 |
| 3 ops | Brezhnev Doctrine, Vietnam Revolts | 5     | 3 + 1 + 1         |
| 1 op  | Red Scare, Vietnam Revolts         | 1     | 1 - 1 + 1         |
| China | Vietnam Revolts                    | 6     | 4 + 1 + 1         |
| China | Vietnam Revolts, Red Scare         | 5     | 4 - 1 + 1 + 1     |

Applying the maximum last would make the second card worth 4, so Brezhnev
Doctrine would be a disadvantage. Applying the minimum before SE Asia would make
the fourth worth 2.

#### Who modifiers apply to

A modifier belongs to a player, not to a card (7.4.1). It applies to whoever is
conducting operations, no matter who played the card, or whose hand it came
from. For example, if the US plays "Lone Gunman", then the USSR's modifiers are
used.

#### What modifiers apply to

They apply to a card for all purposes (7.4.2). As well as operations and the
space race, this includes events that give operations "as if" a card was played,
and those that need a card of a certain value to be discarded.

Scoring cards are not Operations cards, so are never modified.

#### Playing Red Scare/Purge more than once

It isn't removed after the event, so can be brought back in the same turn by SALT
Negotiations or Star Wars. Its effect accumulates. If each player plays it, then
both are affected.

#### Example from rules, Section 7.4

Some event cards modify the Operations value of cards that follow.  These
modifiers should be applied in aggregate, and can modify ‘The China Card’.

> EXAMPLE: The US player plays the Red Scare/Purge event during the Headline
Phase. Ordinarily, all USSR cards would subtract one from their Operations
value. However, for his Headline card, the USSR played Vietnam Revolts.
This event gives the Soviet player +1 to all operations played in SE Asia.
For his first play, the USSR chooses ‘The China Card’. He plays all points
in SE Asia for 5 operations points.  This is modified by the Vietnam Revolts
card, giving the USSR player 6 operation points.  However, the US Red
Scare/Purge card brings the total down to 5 operations points.

#### Implementation

Each card describes its own effect, by providing an `OpsModifier` when it is
placed in effect for the turn. `OpsModifiers` finds the ones that affect a player,
and `OpsCounter` combines them. Also see their test cases.

The bonus for The China Card is part of the card itself. See `Card#ops_counter`.


## Changing the Value of a Die Roll

#### Realignments

 * **Iran-Contra Scandal**

#### Coups

 * **SALT Negotiations** changes the value of the die roll only.  Military
 Ops are not affected.
 * **Latin American Death Squads** changes the value of the die roll only
 (see Ruling #4). Military Ops are not affected.

#### Implementation

Generate a die roll using `Die#roll`, then add the total from
`DieRollModifiers`. There is no lower limit, see Ruling #4a.

Each card describes its own effect, by providing a `CoupModifier` or a
`RealignmentModifier` when it is placed in effect for the turn. If it affects
both players then it is placed in effect once for each of them.

`DieRollModifiers` only decides how modifiers are combined, and shouldn't need to
know about any specific card.

## Changing How a Region is Scored

 * **Formosan Resolution** scores Taiwan as a battleground while the US controls
 it. This isn't always good for the US, as domination also needs a country that
 isn't a battleground. Also applies to final scoring.
 * **Shuttle Diplomacy** subtracts a battleground from the USSR, once only. It
 doesn't apply to final scoring.

Shuttle Diplomacy scores the battleground as if nobody controls it. Leaving it out
of the region instead would be wrong: the US could gain control by controlling all
of the others, and so could the USSR.

#### Implementation

Each card describes its own effect, by providing a `ScoringModifier` when it is
placed in effect. `ScoreRegion` asks each one if it applies, how it changes the
countries, and if anything should happen afterwards. The countries on the board
are never changed.

## TODO

### Unaddressed Items

 * **A human-readable log mechanism**: makes every action taken by the
 game presentable to the player. Should leave no ambiguities about the
 order of play and the reasons for certain outcomes (such as a decreased
 ops value of card, etc.)
