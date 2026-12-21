// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Album} from "./Album.sol";
import {Card, Result} from "./Card.sol";

struct Stamp {
    uint8 stop;
    uint8 points;
    uint8 crest;
}

struct Pass {
    uint8 count;
    uint8 points;
    uint8 varieties;
}

library Passport {
    function stamp(Card memory c, uint8 club, uint8 stop) private pure returns (Stamp memory) {
        uint8 silk = c.home == club ? c.silkH : c.silkA;
        uint8 kinds = c.home == club ? c.kindsH : c.kindsA;
        return Stamp({stop: stop, points: Result.points(c, club), crest: (kinds - 1) * 3 + silk});
    }

    function trim(Stamp[7] memory window, uint8 n) private pure {
        // Newest first. Moving on ties discards the earliest minimum.
        uint8 drop;
        for (uint8 i = 1; i < n; ++i) {
            if (window[i].points <= window[drop].points) drop = i;
        }
        window[drop].stop = 0;
    }

    function collect(Album.Archive storage db, uint8 club, uint8 through) internal view returns (Pass memory p) {
        Stamp[7] memory window;
        uint8 n;
        for (uint8 i = through; i != 0 && n < 7; --i) {
            Card memory c = Album.current(db, i);
            if (Result.includes(c, club)) window[n++] = stamp(c, club, i);
        }
        if (n == 7) trim(window, n);
        uint16 used;
        for (uint8 i; i < n; ++i) {
            if (window[i].stop == 0) continue;
            ++p.count;
            p.points += window[i].points;
            uint16 bit = uint16(1) << window[i].crest;
            if (bit & used == 0) ++p.varieties;
            used |= bit;
        }
    }
}
