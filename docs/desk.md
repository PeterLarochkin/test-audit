# Match desk notes

## Import

Serial numbers belong to a game and heat together. Original data is revision
zero. Take the greatest serial received, even when delivery is out of order.
Reusing a serial always repeats exactly the same payload. For example, if
heat 4 of game 2 arrives at revisions 5, 9 and 6, use revision 9. Heat 5
of that game may still be at revision 1. A review is an edit to the tape,
not an extra heat.

## Club panel

form(club, through) uses the same week cut as standings. It lists wins,
draws, losses, the current consecutive wins at the end of the played
schedule and the longest such sequence. The week of play takes precedence
over when the desk entered the result.

The desk's schedule for one club, read as of week 5, can look like this:

| Week | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Official result | Win | Pending | Win | Draw | Win |

The panel should show three wins, one draw, no loss, a current run of one
and a best run of two. With week 4 withdrawn the club would have a current
and best run of three.

## What's new

Publications, withdrawals and changes of an official tape create bulletins.
Use the board at the time of the event, including for a withdrawal. The
first message is 1. Numbers are global and strictly consecutive. A duplicate
operation or a serial-only advance produces no new message.

The club's news strip has one card per game showing its latest event, newest
first. Keep withdrawal notices in the strip. Start news(club, 0, limit) with
a limit from 1 to 15. To read more, pass the returned cursor as the exclusive
upper bound. Stop at cursor 0. A final empty page is allowed. Restart the
strip after writes. For a fixed snapshot, scrolling with different page sizes
must show the same cards in the same order.
