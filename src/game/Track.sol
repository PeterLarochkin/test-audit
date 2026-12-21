// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Heat} from "../Types.sol";

library Track {
    function run(uint8 wind, uint8 pattern) internal pure returns (Heat memory result) {
        uint8 hits;
        for (uint8 bit = 4; bit > 0; --bit) {
            uint8 pace = (pattern >> (bit - 1)) & 1;
            if (pace == wind % 2) ++hits;
            wind = (wind + pace + 1) % 5;
        }
        result.points = 1 + hits / 2;
        result.ribbon = wind % 3;
        result.wind = wind;
    }
}
