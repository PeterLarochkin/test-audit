// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Card, Result} from "./Card.sol";
import {Album} from "./Album.sol";

struct Run {
    uint8 games;
    uint8 head;
    uint8 tail;
    uint8 best;
    uint8 start;
}

library Sequence {
    function append(Run memory r, bool win) private pure {
        ++r.games;
        if (win) {
            ++r.tail;
            if (r.tail == r.games) ++r.head;
            if (r.tail > r.best) {
                r.best = r.tail;
                r.start = r.games - r.tail + 1;
            }
        } else {
            r.tail = 0;
        }
    }

    function at(Album.Archive storage catalog, uint8 club, uint8 through, uint16 edition)
        internal
        view
        returns (Run memory total)
    {
        require(edition <= catalog.latest);
        for (uint8 i = 1; i <= through; ++i) {
            Card memory c = Album.read(catalog, i, edition);
            if (Result.includes(c, club)) append(total, Result.points(c, club) == 3);
        }
    }
}
