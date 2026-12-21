// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Card, Result} from "./Card.sol";
import {Album} from "./Album.sol";

library Registry {
    struct Index {
        mapping(uint8 => uint16) serial;
        Album.Archive album;
    }

    function replace(Index storage db, uint8 stop, uint16 serial, Card memory c) internal {
        Album.checkStop(stop);
        require(serial > 0);
        if (db.serial[stop] >= serial) return;
        // A newer identical card still supersedes intermediate submissions.
        db.serial[stop] = serial;
        if (!Result.equal(Album.current(db.album, stop), c)) Album.file(db.album, stop, c);
    }
}
