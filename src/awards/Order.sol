// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Matrix, Matching} from "./Selection.sol";

library Order {
    struct Graph {
        uint16[7] choices;
        uint16 locked;
    }

    function bit(uint8 leg) private pure returns (uint16) {
        return uint16(1) << leg;
    }

    function build(Matrix memory m, Matching memory a) private pure returns (Graph memory g) {
        for (uint8 leg = 1; leg <= 12; ++leg) {
            // Unused legs behave like dummy rows in a square assignment.
            // Their zero-weight edges are tight exactly at zero-price columns.
            if (a.price[leg] == 0) g.choices[0] |= bit(leg);
            for (uint8 club = 1; club <= 6; ++club) {
                uint16 value = m.score[club][leg];
                if (value != 0 && value == a.credit[club] + a.price[leg]) g.choices[club] |= bit(leg);
            }
        }
    }

    function first(uint16 mask) private pure returns (uint8 leg) {
        leg = 1;
        while (mask & bit(leg) == 0) ++leg;
    }

    // Extend the tree in place. Each link points to a leg already in the tree,
    // so the exchange can be replayed without a separate cycle check.
    function routes(Matching memory a, Graph memory g, uint8 released, uint8 preferred)
        private
        pure
        returns (uint16 reached, uint8[13] memory next)
    {
        reached = bit(released);
        for (uint8 round = 1; round < 6; ++round) {
            uint16 before = reached;
            for (uint8 leg = 12; leg != 0; --leg) {
                if ((reached | g.locked) & bit(leg) != 0) continue;
                uint16 targets = g.choices[a.owner[leg]] & reached;
                if (targets == 0) continue;
                next[leg] = first(targets);
                reached |= bit(leg);
                if (leg == preferred) return (reached, next);
            }
            if (before == reached) break;
        }
    }

    function place(Matching memory a, Graph memory g, uint8 club) private pure {
        uint8 from = 1;
        while (a.owner[from] != club) ++from;
        uint16 options = g.choices[club] & ~g.locked;
        uint8 preferred = first(options);
        if (preferred == from) {
            g.locked |= bit(from);
            return;
        }
        (uint16 reached, uint8[13] memory next) = routes(a, g, from, preferred);
        uint8 dest = first(options & reached);
        g.locked |= bit(dest);
        if (dest == from) return;
        a.owner[from] = 0;
        while (dest != 0) {
            uint8 displaced = a.owner[dest];
            a.owner[dest] = club;
            club = displaced;
            dest = next[dest];
        }
    }

    function settle(Matrix memory m, Matching memory a) internal pure returns (bool) {
        for (uint8 j = 1; j <= 12; ++j) {
            if (a.owner[j] != 0 && m.score[a.owner[j]][j] == 0) return false;
        }
        Graph memory g = build(m, a);
        for (uint8 i = 1; i <= 6; ++i) {
            place(a, g, m.order[i]);
        }
        return true;
    }
}
