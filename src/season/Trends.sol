// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Form} from "../Types.sol";
import {Book} from "./Book.sol";
import {Calendar} from "./Calendar.sol";

library Trends {
    function form(Book.Season storage s, uint8 club, uint8 through) internal view returns (Form memory f) {
        Calendar.checkClub(club);
        Calendar.checkWeek(through);
        for (uint8 week = 1; week <= through; ++week) {
            Book.Line memory line = s.results[club][week];
            if (line.earned == 3) {
                ++f.wins;
                ++f.currentRun;
                if (f.currentRun > f.longestRun) f.longestRun = f.currentRun;
            } else {
                if (line.opponent == 0) continue;
                f.currentRun = 0;
                if (line.earned == 1) ++f.draws;
                else ++f.losses;
            }
        }
    }
}
