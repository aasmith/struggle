## Twilight Struggle
#### *The Cold War, 1945—1989*

An attempt to create a faithful clone of the board game Twilight Struggle.

<http://github.com/aasmith/struggle>

### Synopsis

`struggle` aims to be a rules-enforced version of the board game
Twilight Struggle. It has three logical parts:

 1. The representation of the game, encompassing all state needed to
    represent an active game, as well as a rules engine to enforce rules
    and inputs
 2. A CLI or other basic input/output system for playing a game locally
 3. A web API and UI for allowing play over networks

### Current Status

Two people can play a whole game on the command line, at the same keyboard.
There's no web version yet.

The game supports all aspects of a player's move: events, influence, coups and
realignments.

The events of every card in the deck are implemented. This doesn't include the
optional cards (104 to 110).

Also see DESIGN.md.

### Requirements

Ruby 3.4 or higher.

### Install

Clone the project from github:

`git clone git://github.com/aasmith/struggle`

### Playing

`bin/struggle`

The terminal should be at least 136 wide and 36 tall. The log of what has happened
is next to the map if it's 177 or wider.

A red or blue frame means that only the USSR or the US should be looking. Without one,
both players can. Windows that are less than 40 tall only have the sides of it.

The question is always at the bottom:

 * Choose a card by its number to read it, and then what it's for. Nothing happens to
   it until then, and `b` goes back. Both can be typed at once, so `3i` uses the third
   card for influence. A faint card can't be used right now, and its number shows why.
 * Choose a country by typing the start of its name, such as `west g`.
 * Place influence in several countries at once with `italy 2, poland`.

These can be typed instead of an answer. `?` lists them:

 * `hand` shows your hand, with what is written on each card.
 * `card nato` shows any card, by the start of its name. `card 3` is the third one in
   your hand.
 * `log` shows everything that has happened.
 * `effects` shows everything in effect, and what it does.
 * `map` shows the map by itself.
 * `undo` takes back the latest move. That also works before the other player presses
   return to see their hand. Once somebody has learned something from it, such as what
   was rolled, you both have to agree. The dice are different after that.
 * `quit` stops playing. Start it again to continue, or to choose between the games that
   aren't finished. Closing the window does the same.

Every game is kept in the `games` folder, including the cards that each player had. If one
of the rules is fixed, then a game can only be continued if that makes no difference to
what has happened in it so far.

### Developers

Running tests:

`RUBYOPT=-w RAKEOPT=-q rake`

This uses every core. Set `NCPU` to use fewer. Each test class runs on a single core, so
give a slow test a class of its own.

Finding the slowest tests, and the ones that allocate the most objects. Both of these have
to be on a single core:

`NCPU=1 A=-v rake | sort -t= -k2 -rn | head`

`NCPU=1 A=-g rake`

Running a test:

`RUBYOPT=-w RAKEOPT=-q rake N=test_name`

Playing lots of random games, to look for moves that crash the game, leave it
stuck, or break something that should always be true, such as every card being in
exactly one place:

`rake fuzz`

Set `GAMES` to change how many. When a game fails its seed is shown, which can
be used to repeat it:

`GAME_SEED=123 rake fuzz`

Checking that the tests would notice a mistake. This changes the code in small ways,
and expects a test to fail each time:

`rake mutate`

That only covers methods that have changed since the last commit. New files have to be
staged first. To choose a class instead, along with anything inside it:

`CLASS=OpsCounter rake mutate`

`rake mutate:all` covers everything, but takes about 15 minutes.

The report shows one change for each method that no test noticed. Either a test is
missing, or the code isn't needed. To see all of them for a method:

`METHOD=OpsCounter#accept rake mutate:survivors`

Seeing every step that the engine takes during a test:

`STRUGGLE_DEBUG_ENGINE=1 rake N=test_name`

### License

##### Copyright &copy; 2014 Andrew A. Smith <andy@tinnedfruit.org>

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
'Software'), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
