// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

struct Card {
    uint8 game;
    uint8 home;
    uint8 away;
    uint8 left;
    uint8 right;
    uint8 leader;
    uint8 silkH;
    uint8 silkA;
    uint8 kindsH;
    uint8 kindsA;
}

library Result {
    function equal(Card memory a, Card memory b) internal pure returns (bool) {
        return a.game == b.game && a.home == b.home && a.away == b.away && a.left == b.left && a.right == b.right
            && a.leader == b.leader && a.kindsH == b.kindsH && a.kindsA == b.kindsA && a.silkH == b.silkH
            && a.silkA == b.silkA;
    }

    function includes(Card memory c, uint8 club) internal pure returns (bool) {
        return c.home == club || c.away == club;
    }

    function points(Card memory c, uint8 club) internal pure returns (uint8) {
        if (c.leader == 0) return 1;
        return (club == c.home) == (c.leader == 1) ? 3 : 0;
    }

    function rival(Card memory c, uint8 club) internal pure returns (uint8) {
        return club == c.home ? c.away : c.home;
    }
}
