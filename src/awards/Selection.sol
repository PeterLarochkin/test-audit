// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

struct Matrix {
    uint16[13][7] score;
    uint8[7] order;
}

struct Matching {
    uint8[13] owner;
    uint16[7] credit;
    uint16[13] price;
}

struct Honours {
    uint8[6] legs;
    uint16 retained;
    uint16 closing;
    uint8 laureate;
}

library Selection {
    // At most six selected legs, each worth at most 24 closing points.
    uint16 internal constant UNIT = 145;

    // Larger than the combined performance component of all six clubs.
    uint16 internal constant ENTRY = 22000;

    function value(uint8 opening, uint8 closing) internal pure returns (uint16) {
        if (opening == 0 || closing == 0) return 0;
        uint8 stable = opening < closing ? opening : closing;
        return ENTRY + UNIT * stable + closing;
    }

    function describe(Matrix memory m, Matching memory match_) internal pure returns (Honours memory result) {
        for (uint8 leg = 1; leg <= 12; ++leg) {
            uint8 club = match_.owner[leg];
            if (club != 0) result.legs[club - 1] = leg;
        }
        uint16 best;
        for (uint8 lane = 1; lane <= 6; ++lane) {
            uint8 club = m.order[lane];
            uint16 mark = m.score[club][result.legs[club - 1]];
            mark -= ENTRY;
            result.retained += mark / UNIT;
            result.closing += mark % UNIT;
            if (mark > best) {
                best = mark;
                result.laureate = club;
            }
        }
    }
}
