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

Current development is focused on getting the game engine to a playable state. 

The game now supports all aspects of a player's move: events, influence,
coups and realignments.

The events of every card in the deck are implemented. This doesn't include the
optional cards (104 to 110).

Also see DESIGN.md.

### Requirements

Ruby 3.4 or higher.

### Install

Clone the project from github:

`git clone git://github.com/aasmith/struggle`

No interactive version exists yet. `bin/struggle` is going to be one, for two
players on the command line.

### Developers

Running tests:

`TESTOPTS=-p RUBYOPT=-w RAKEOPT=-q rake`

Add `-g` to `TESTOPTS` to get GC stats.
Add `--profile` to `TESTOPTS` to show slowest tests.

Running a test:

`TESTOPTS=-p RUBYOPT=-w RAKEOPT=-q rake N=test_name`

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
