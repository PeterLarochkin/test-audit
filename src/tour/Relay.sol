// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Album} from "./Album.sol";
import {Split, Leg} from "./Leg.sol";

library Relay {
    struct Grid {
        uint8[7] lane;
        uint16[7] total;
    }

    function advance(Grid memory grid, Split memory s) private pure {
        uint8[7] memory next;
        for (uint8 i = 1; i <= 6; ++i) {
            grid.total[grid.lane[i]] += s.marks[i];
            next[i] = grid.lane[s.lanes[i]];
        }
        grid.lane = next;
    }

    function crown(Album.Archive storage db) internal view returns (uint8 winner) {
        Grid memory grid;
        grid.lane = Leg.seed();
        for (uint8 i; i < Album.STOPS / Leg.SIZE; ++i) {
            Split memory leg = Leg.measure(db, i);
            if (!leg.complete) return 0;
            advance(grid, leg);
        }
        // Scan in final lane order so equal totals keep the earliest finisher.
        for (uint8 i = 1; i <= 6; ++i) {
            uint8 club = grid.lane[i];
            if (winner == 0 || grid.total[club] > grid.total[winner]) winner = club;
        }
    }
}
