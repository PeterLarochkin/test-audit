// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Card} from "./Card.sol";

library Album {
    uint8 internal constant STOPS = 96;

    struct Print {
        uint16 edition;
        Card result;
    }

    struct Archive {
        uint16 latest;
        mapping(uint8 => Print[]) history;
    }

    function checkStop(uint8 stop) internal pure {
        require(stop > 0 && stop <= STOPS);
    }

    function file(Archive storage catalog, uint8 stop, Card memory card) internal {
        uint16 n = ++catalog.latest;
        catalog.history[stop].push(Print({edition: n, result: card}));
    }

    function current(Archive storage catalog, uint8 stop) internal view returns (Card memory result) {
        Print[] storage strip = catalog.history[stop];
        if (strip.length > 0) return strip[strip.length - 1].result;
    }

    function read(Archive storage catalog, uint8 stop, uint16 edition) internal view returns (Card memory result) {
        checkStop(stop);
        require(edition <= catalog.latest);
        Print[] storage strip = catalog.history[stop];
        // Find the first change strictly after the requested edition.
        uint256 lo;
        uint256 hi = strip.length;
        while (lo < hi) {
            uint256 mid = lo + (hi - lo) / 2;
            if (strip[mid].edition <= edition) lo = mid + 1;
            else hi = mid;
        }
        if (lo > 0) return strip[lo - 1].result;
    }
}
