// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;
import {Fixture} from "../Types.sol";

library Calendar {
    uint8 internal constant GAMES = 15;
    uint8 internal constant WEEKS = 5;
    uint8 internal constant CLUBS = 6;

    // Round robin. Club 1 is fixed, the other five rotate around it.
    function fixture(uint8 game) internal pure returns (Fixture memory f) {
        require(game > 0 && game <= GAMES);
        uint8 week = (game - 1) / 3;
        uint8 position = (game - 1) % 3;
        f.week = week + 1;
        f.home = position == 0 ? 1 : 2 + (week + position) % 5;
        f.away = 2 + (week + 5 - position) % 5;
    }

    function involves(Fixture memory f, uint8 club) internal pure returns (bool) {
        return f.home == club || f.away == club;
    }

    function checkWeek(uint8 week) internal pure {
        require(week > 0 && week <= WEEKS);
    }

    function checkClub(uint8 club) internal pure {
        require(club > 0 && club <= CLUBS);
    }
}
