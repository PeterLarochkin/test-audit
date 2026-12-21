// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Standing} from "../Types.sol";
import {Book} from "./Book.sol";

library Ranking {
    function table(Book.Season storage s, uint8 through) internal view returns (Standing[] memory rows) {
        rows = Book.teams(s, through);
        for (uint8 i; i < rows.length; ++i) {
            rows[i].mini = miniPoints(s, rows, i, through);
        }
        sort(rows);
    }

    function miniPoints(Book.Season storage s, Standing[] memory clubs, uint8 index, uint8 through)
        private
        view
        returns (uint8 points)
    {
        Standing memory subject = clubs[index];
        for (uint8 week = 1; week <= through; ++week) {
            Book.Line memory line = s.results[subject.club][week];
            if (line.opponent == 0) continue;
            if (clubs[line.opponent - 1].points == subject.points) points += line.earned;
        }
    }

    function ahead(Standing memory a, Standing memory b) private pure returns (bool) {
        if (a.points != b.points) return a.points > b.points;
        if (a.mini != b.mini) return a.mini > b.mini;
        uint8 left = a.scored + b.conceded;
        uint8 right = b.scored + a.conceded;
        if (left != right) return left > right;
        if (a.scored != b.scored) return a.scored > b.scored;
        return a.club < b.club;
    }

    function sort(Standing[] memory rows) private pure {
        for (uint8 i = 1; i < rows.length; ++i) {
            Standing memory item = rows[i];
            uint8 pos = i;
            while (pos > 0 && ahead(item, rows[pos - 1])) {
                rows[pos] = rows[pos - 1];
                --pos;
            }
            rows[pos] = item;
        }
    }
}
