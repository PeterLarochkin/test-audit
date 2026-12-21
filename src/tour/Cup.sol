// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Album} from "./Album.sol";
import {Field, Sheet, Row} from "./Field.sol";

library Cup {
    function ahead(Row memory a, Row memory b) private pure returns (bool) {
        uint32 left = uint32(a.points) * (b.played == 0 ? 1 : b.played);
        uint32 right = uint32(b.points) * (a.played == 0 ? 1 : a.played);
        if (left != right) return left > right;
        if (a.field != b.field) return a.field > b.field;
        if (a.played != b.played) return a.played > b.played;
        return a.club < b.club;
    }

    function table(Album.Archive storage db, uint8 through) internal view returns (Row[6] memory rows) {
        Sheet memory s = Field.build(db, through);
        for (uint8 i = 1; i <= 6; ++i) {
            Row memory row = s.clubs[i];
            row.field = Field.opposition(s, i);
            uint8 j = i - 1;
            while (j > 0 && ahead(row, rows[j - 1])) {
                rows[j] = rows[j - 1];
                --j;
            }
            rows[j] = row;
        }
    }
}
