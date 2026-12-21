// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Album} from "../tour/Album.sol";
import {Leg, Split} from "../tour/Leg.sol";
import {Matrix, Selection} from "./Selection.sol";

library Judges {
    struct Scores {
        uint8[13][7] points;
        uint8[7] lanes;
        bool complete;
    }

    function read(Album.Archive storage album, uint16 edition) private view returns (Scores memory s) {
        s.lanes = Leg.seed();
        for (uint8 leg = 1; leg <= 12; ++leg) {
            Split memory split = Leg.at(album, leg - 1, edition);
            if (!split.complete) return s;
            uint8[7] memory next;
            for (uint8 lane = 1; lane <= 6; ++lane) {
                s.points[s.lanes[lane]][leg] = split.marks[lane];
                next[lane] = s.lanes[split.lanes[lane]];
            }
            s.lanes = next;
        }
        s.complete = true;
    }

    function sheet(Album.Archive storage album, uint16 opening, uint16 closing)
        internal
        view
        returns (Matrix memory m)
    {
        require(opening <= closing && closing <= album.latest);
        Scores memory a = read(album, opening);
        if (!a.complete) return m;
        Scores memory b = opening == closing ? a : read(album, closing);
        if (!b.complete) return m;
        m.order = b.lanes;
        for (uint8 club = 1; club <= 6; ++club) {
            for (uint8 leg = 1; leg <= 12; ++leg) {
                m.score[club][leg] = Selection.value(a.points[club][leg], b.points[club][leg]);
            }
        }
    }
}
