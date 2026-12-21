// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Board, Fixture, Standing} from "../Types.sol";
import {Calendar} from "./Calendar.sol";

library Book {
    struct Line {
        uint8 opponent;
        uint8 earned;
        uint8 scored;
        uint8 conceded;
    }

    struct Season {
        mapping(uint8 club => mapping(uint8 week => Line)) results;
    }

    function points(uint8 leader, uint8 side) private pure returns (uint8) {
        if (leader == 0) return 1;
        return leader == side ? 3 : 0;
    }

    function post(Season storage s, Fixture memory f, Board memory b) internal {
        s.results[f.home][f.week] =
            Line({opponent: f.away, earned: points(b.leader, 1), scored: b.home, conceded: b.away});
        s.results[f.away][f.week] =
            Line({opponent: f.home, earned: points(b.leader, 2), scored: b.away, conceded: b.home});
    }

    function remove(Season storage s, Fixture memory f) internal {
        delete s.results[f.home][f.week];
        delete s.results[f.away][f.week];
    }

    function total(Season storage s, uint8 club, uint8 through) internal view returns (Standing memory row) {
        row.club = club;
        for (uint8 week = 1; week <= through; ++week) {
            Line memory line = s.results[club][week];
            if (line.opponent == 0) continue;
            ++row.played;
            row.points += line.earned;
            row.scored += line.scored;
            row.conceded += line.conceded;
        }
    }

    function teams(Season storage s, uint8 through) internal view returns (Standing[] memory rows) {
        Calendar.checkWeek(through);
        rows = new Standing[](Calendar.CLUBS);
        for (uint8 i; i < rows.length; ++i) {
            rows[i] = total(s, i + 1, through);
        }
    }
}
