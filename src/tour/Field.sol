// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Card, Result} from "./Card.sol";
import {Album} from "./Album.sol";

struct Row {
    uint8 club;
    uint8 played;
    uint16 points;
    uint16 field;
}

struct Sheet {
    Row[7] clubs;
    uint16[7][7] points;
    bool[7][7] met;
}

library Field {
    function enter(Sheet memory s, Card memory c, uint8 club) private pure {
        uint8 other = Result.rival(c, club);
        uint8 points = Result.points(c, club);
        ++s.clubs[club].played;
        s.clubs[club].points += points;
        s.points[club][other] += points;
        s.met[club][other] = true;
    }

    function build(Album.Archive storage db, uint8 through) internal view returns (Sheet memory s) {
        for (uint8 i = 1; i <= 6; ++i) {
            s.clubs[i].club = i;
        }
        for (uint8 i = 1; i <= through; ++i) {
            Card memory c = Album.current(db, i);
            if (c.game == 0) continue;
            enter(s, c, c.home);
            enter(s, c, c.away);
        }
    }

    function opposition(Sheet memory s, uint8 club) internal pure returns (uint16 score) {
        uint8 n;
        uint16 lo = type(uint16).max;
        uint16 hi;
        for (uint8 i = 1; i <= 6; ++i) {
            if (!s.met[club][i]) continue;
            uint16 value = s.clubs[i].points - s.points[i][club];
            if (value < lo) lo = value;
            if (value > hi) hi = value;
            ++n;
            score += value;
        }
        if (n >= 4) score -= lo + hi;
    }
}
