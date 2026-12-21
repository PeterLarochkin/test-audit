// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Heat} from "../Types.sol";
import {Track} from "./Track.sol";

library Tape {
    uint8 internal constant LENGTH = 12;

    struct Race {
        uint8 finished;
        uint8 pending;
        uint8 prefix;
        uint8[12] patterns;
        uint16[12] revisions;
        Heat[12] results;
    }

    function append(Race storage race, bytes calldata paces) internal {
        uint256 size = 4 * race.finished + race.pending + paces.length;
        require(paces.length > 0 && size <= 4 * LENGTH);
        for (uint256 i; i < paces.length; ++i) {
            uint8 bit = uint8(paces[i]);
            require(bit <= 1);
            race.prefix = race.prefix * 2 + bit;
            if (++race.pending == 4) {
                uint8 cursor = race.finished;
                race.patterns[cursor] = race.prefix;
                race.results[cursor] = Track.run(startWind(race, cursor), race.prefix);
                ++race.finished;
                race.pending = 0;
                race.prefix = 0;
            }
        }
    }

    function startWind(Race storage race, uint8 cursor) internal view returns (uint8) {
        return cursor == 0 ? 0 : race.results[cursor - 1].wind;
    }

    function correct(Race storage race, uint8 index, uint16 revision, uint8 pattern) internal returns (bool changed) {
        require(index < race.finished && pattern < 16 && revision > 0);
        if (revision <= race.revisions[index]) return false;
        race.revisions[index] = revision;
        if (race.patterns[index] == pattern) return false;
        race.patterns[index] = pattern;
        replay(race, index);
        return true;
    }

    function replay(Race storage race, uint8 from) private {
        uint8 wind = startWind(race, from);
        for (uint8 i = from; i < race.finished; ++i) {
            Heat memory next = Track.run(wind, race.patterns[i]);
            race.results[i] = next;
            wind = next.wind;
        }
    }
}
