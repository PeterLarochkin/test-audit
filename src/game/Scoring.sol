// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Board, Heat} from "../Types.sol";
import {Tape} from "./Tape.sol";

library Scoring {
    struct Side {
        uint8 points;
        uint8 kinds;
        bool[3] seen;
    }

    function add(Side memory side, Heat memory h) private pure {
        side.points += h.points;
        if (!side.seen[h.ribbon]) {
            ++side.kinds;
            side.seen[h.ribbon] = true;
        }
    }

    function board(Tape.Race storage race) internal view returns (Board memory b) {
        Side memory home;
        Side memory away;
        uint8 first = race.finished > 6 ? race.finished - 6 : 0;
        for (uint8 i = first; i < race.finished; ++i) {
            if (i % 2 == 0) add(home, race.results[i]);
            else add(away, race.results[i]);
        }
        b.home = home.points;
        b.away = away.points;
        b.homeKinds = home.kinds;
        b.awayKinds = away.kinds;
        if (b.home != b.away) b.leader = b.home > b.away ? 1 : 2;
        else if (b.homeKinds != b.awayKinds) b.leader = b.homeKinds > b.awayKinds ? 1 : 2;
    }

    function favorite(Tape.Race storage race, uint8 side) internal view returns (uint8) {
        require(side == 1 || side == 2);
        uint8[3] memory counts;
        for (uint8 i = side - 1; i < race.finished; i += 2) {
            ++counts[race.results[i].ribbon];
        }
        uint8 best = 3;
        uint8 most;
        for (uint8 i; i < 3; ++i) {
            if (counts[i] > most) {
                best = i;
                most = counts[i];
            }
        }
        return best;
    }
}
