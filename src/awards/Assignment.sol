// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Matrix, Matching} from "./Selection.sol";

library Assignment {
    uint16 private constant INF = type(uint16).max;

    struct Tree {
        uint16[13] slack;
        uint8[13] parent;
        bool[13] seen;
    }

    // Hungarian search. Slot zero holds the free club at the root of the tree.
    function extend(Matrix memory m, Matching memory a, Tree memory t, uint8 slot) private pure returns (uint8 next) {
        t.seen[slot] = true;
        uint8 club = a.owner[slot];
        uint16 step = INF;
        for (uint8 j = 1; j <= 12; ++j) {
            if (t.seen[j]) continue;
            uint16 gap = a.credit[club] + a.price[j] - m.score[club][j];
            if (gap < t.slack[j]) {
                t.slack[j] = gap;
                t.parent[j] = slot;
            }
            if (t.slack[j] < step) {
                next = j;
                step = t.slack[j];
            }
        }
        for (uint8 j; j <= 12; ++j) {
            if (t.seen[j]) {
                a.credit[a.owner[j]] -= step;
                if (j != 0) a.price[j] += step;
            } else {
                t.slack[j] -= step;
            }
        }
    }

    function solve(Matrix memory m) internal pure returns (Matching memory a) {
        for (uint8 club = 1; club <= 6; ++club) {
            Tree memory t;
            for (uint8 j = 1; j <= 12; ++j) {
                if (m.score[club][j] > a.credit[club]) a.credit[club] = m.score[club][j];
                t.slack[j] = INF;
            }
            a.owner[0] = club;
            uint8 slot;
            do {
                slot = extend(m, a, t, slot);
            } while (a.owner[slot] != 0);
            while (slot != 0) {
                uint8 prior = t.parent[slot];
                a.owner[slot] = a.owner[prior];
                slot = prior;
            }
        }
        a.owner[0] = 0;
    }
}
