// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Album} from "./Album.sol";
import {Card, Result} from "./Card.sol";

struct Split {
    bool complete;
    uint8[7] lanes;
    uint8[7] marks;
}

library Leg {
    uint8 internal constant SIZE = 8;

    function seed() internal pure returns (uint8[7] memory lane) {
        for (uint8 i = 1; i <= 6; ++i) {
            lane[i] = i;
        }
    }

    function measure(Album.Archive storage db, uint8 leg) internal view returns (Split memory s) {
        return at(db, leg, db.latest);
    }

    function at(Album.Archive storage db, uint8 leg, uint16 edition) internal view returns (Split memory s) {
        s.lanes = seed();
        uint8 start = leg * SIZE;
        for (uint8 i = 1; i <= SIZE; ++i) {
            Card memory c = edition == db.latest ? Album.current(db, start + i) : Album.read(db, start + i, edition);
            if (c.game == 0) return s;
            s.marks[c.home] += Result.points(c, c.home);
            s.marks[c.away] += Result.points(c, c.away);
            if (c.leader != 0) {
                (s.lanes[c.home], s.lanes[c.away]) = (s.lanes[c.away], s.lanes[c.home]);
            }
        }
        s.complete = true;
    }
}
