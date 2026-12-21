# Tour handbook

## Results desk

A tour has 96 numbered stops. Organizers select performances from the league
repertoire. One game can supply any number of stops. A stop holds the last
accepted card or is empty. The club numbers and the fixture pairs are the same
as in the league.

file(stop, serial, game) submits a card from a currently published game.
erase(stop, serial) submits an empty card. Each stop starts empty at serial 0
and uses the greatest serial received, in the range 1 to 65535. A repeated
serial denotes an identical submission. Cards are frozen at submission. The
tour and the league have separate publication schedules.

A card contains the game number, both club numbers, both board sums (left is
home), the board leader, the final ribbon of each side (silkH and silkA) and
the two distinct ribbon counts on the board (kindsH and kindsA). An empty
card has all fields zero. The album starts at edition zero. Each change of
card contents advances edition() by one. image(stop, number) reads that stop
as of the numbered edition, from zero to the latest inclusive.

## Club displays

Reads with a through argument cover stops 1 through that stop inclusive, in
stop order. Only occupied stops count. A win is worth three points, a draw
one and a loss zero. The club displays use the actual fixture participants.

passport(club, through) uses the most recent seven appearances, or all if
fewer. A full seven entitles the traveller to discard one lowest scoring
appearance, the earliest such appearance when tied. The pass shows the number
retained, their total points and the number of different crests represented.
A crest is the pair of distinct ribbon count and final ribbon for that club
on the card.

sequence(club, through, number) describes that club's appearances at album
edition number. Its fields are games played, lengths of the opening and closing
runs of wins, length of the longest winning run and the one-based appearance
number at which the earliest longest run began. Use zero for a missing run
and its start. Draws and losses end a winning run.

## Cup

cup(through) lists all six clubs with appearances, points and field score.
For the field score each distinct opponent contributes the points it earned
in its games against other clubs besides the club being ranked. With four
or more opponents, set aside one highest and one lowest contribution. Sum
the remainder. The empty sum is zero.

Rank by points per appearance as a fraction (zero for idle clubs), then field
score, then number of appearances, all descending. Smaller club number wins
the remaining ties. The cup and passport use the current edition.

## Closing relay

champion() is zero until all stops are occupied. The closing relay uses
the current tour in twelve legs of eight successive stops, starting at stop 1.
There are six lanes. Club i begins in lane i with zero relay points.

For each leg, total ordinary match points by club number over those eight
stops. The club in lane i at the start of the leg collects the total for
number i. Then read that leg's cards in order. Each decisive result exchanges
the occupants of the lanes numbered by its two participants. A draw leaves
the lanes as they are. Carry both the new lineup and the clubs' accumulated
relay points to the next leg. The highest total wins. Among tied clubs the
one finishing in the lowest numbered lane wins. Return the winning club number.

## Honours

The yearbook desk compares the opening and closing editions of a tour.
Use `honours(opening, closing)` with album edition numbers satisfying
`0 <= opening <= closing <= edition()`. Other arguments revert. The two
editions may coincide. Changes after closing have no effect on the page.

Run the closing relay separately on each edition. Start from the initial
lineup each time. For every club and leg, write down the points the club
collected in that leg, before adding them to its running total. The same
club may earn points from different lanes at the two editions.

The yearbook features one leg for each club. All six leg numbers must be
different. A club can be featured in a leg only if it earned positive points
in that leg at both editions. Its retained points for the leg are the
smaller of its two amounts. Its closing points are the amount earned there
in the closing edition.

The editors choose the page by applying these criteria in order.

1. Maximize the sum of retained points of the six selections.
2. Maximize their sum of closing points.
3. Read the selected leg numbers in the clubs' final lane order at closing,
   from lane 1 through lane 6. At the first position where two pages differ,
   prefer the smaller leg number.

The laureate is the club on the chosen page with the greatest individual
retained points, then greatest individual closing points, then lowest
final lane number at closing.

The returned `legs` array lists the selected leg numbers in club ID order
(club 1 at index 0). Legs are numbered 1 through 12. The fields `retained`
and `closing` give the two page totals. The field `laureate` is a club ID.
Return zero in every field and array element if either edition is missing
any stop or no page includes all six clubs.
