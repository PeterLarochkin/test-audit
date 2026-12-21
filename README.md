# Relay Meridian

A synthetic offline scorekeeper for a six-club league and its touring series.
Start with a fresh Meridian. It includes the league interface of Circuit and
the tour described in [the tour handbook](docs/tour.md). The yearbook desk
selects performances from two editions using the honours rules in the same
handbook. League games are independent. Each session allows up to 512
successful non-query calls across both competitions, including duplicates.
Queries are free.
The address that creates the instance is its sole operator. All reads are
public. The scorekeeper handles no funds and contacts no external services.

## Session rules

Deploy a new Meridian for each session. The deploying address, returned by
`OPERATOR()`, must call `play`, `review`, `publish`, `remove`, `file` and
`erase` directly. A factory that creates the instance becomes its operator.
There is no transfer or reset. The operator is trusted to supply truthful
results and can revise them within the rules.

`actions()` counts successful writes, including repeats and stale submissions.
A reverted call leaves the entire state and counter intact. After
`MAX_ACTIONS()` writes the session remains readable. Further writes revert.
A serial equal to or below the accepted serial is ignored after input validation.
A new serial with the same contents still advances the accepted serial.
Only a change of contents creates a new edition or amendment.

## Run locally

Use Foundry and a local Solidity 0.8.26 compiler targeting Cancun.
The project has no package dependencies.

```sh
forge test --offline --use "$(command -v solc)"
```

## On the track

A game has 12 heats of four steps each. The home club runs first, alternating
with the away club. Wind starts at 0 per game. Each step earns a hit when
its bit equals the parity of the current wind. Then wind becomes
(wind + 1 + bit) modulo 5. Wind carries over across heats, hits do not.
A heat awards 1 + floor(hits / 2) points and the final wind modulo 3 as
a ribbon. heat(game, number) returns points, ribbon and final wind.

play(game, paces) appends a nonempty sequence of raw bytes 0 and 1, up to
the remaining capacity. Packet boundaries have no significance. progress
reports finished heats and pending steps. Only completed heats affect board.
Each club counts its last three completed heats or all if fewer. Higher sum
wins. If equal, more distinct ribbons among those heats wins. Remaining ties
are draws. Board fields are the sums, the two distinct counts and the leader
(0 draw, 1 home, 2 away). favorite(game, side) uses that side's entire completed
history. It returns the most frequent ribbon, selecting the smallest ribbon
in a tie, or 3 if empty. Side 1 is home and side 2 is away.

review(game, number, revision, pattern) replaces the four input bits of one
completed heat. Revisions are 1..65535. A pattern is 0..15, most significant
bit first. Corrections can arrive before or after publication. The corrected game must agree with
playing the current tape from scratch, including when play resumes.

## League operations

IDs start at 1. There are 15 games, six clubs and five weeks. Each week has
three games. fixture(game) is the schedule. A game can be played at any time.
publish(game) makes a completed game official. remove(game) withdraws it
from the table without deleting its tape. Both operations are idempotent.
Reviews of published games take effect immediately.

standings(through) lists all six clubs using only currently published games
scheduled through that week inclusive. Use 3 league points for a win, 1 for
a draw and 0 for a loss. Scored and conceded refer to the raw board sums.
Sort by league points, mini-table points, score difference and scored, all
descending, then club ID ascending. Mini-table points count only matches
between clubs with the same league points in this view. Compute this group
once before applying further tie breakers.

See [the match desk notes](docs/desk.md) for examples, form and news rules.
Game, week, club, heat and stop identifiers are one-based. Out-of-range
inputs to the scoring operations revert. The public `published` mapping
returns false for any unknown game.
