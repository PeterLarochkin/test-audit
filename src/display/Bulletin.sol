// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Entry, Board, Action, Fixture} from "../Types.sol";
import {Calendar} from "../season/Calendar.sol";

library Bulletin {
    struct Feed {
        Entry[] messages;
    }

    function add(Feed storage feed, uint8 game, Action action, Board memory board) internal {
        uint16 next = uint16(feed.messages.length + 1);
        feed.messages.push(Entry({id: next, game: game, action: action, snapshot: board}));
    }

    function page(Feed storage feed, uint8 club, uint16 before, uint8 limit)
        internal
        view
        returns (Entry[] memory entries, uint16 cursor)
    {
        Calendar.checkClub(club);
        require(limit > 0 && limit <= 15);
        uint256 pos = before == 0 ? feed.messages.length : before - 1;
        require(pos <= feed.messages.length);
        Entry[] memory buffer = new Entry[](limit);
        bool[16] memory seen;
        for (uint256 i = pos; i < feed.messages.length; ++i) {
            seen[feed.messages[i].game] = true;
        }
        uint8 filled;
        while (pos > 0 && filled < limit) {
            Entry memory item = feed.messages[--pos];
            if (seen[item.game]) continue;
            Fixture memory f = Calendar.fixture(item.game);
            if (!Calendar.involves(f, club)) continue;
            seen[item.game] = true;
            buffer[filled++] = item;
        }
        entries = new Entry[](filled);
        for (uint8 i; i < filled; ++i) {
            entries[i] = buffer[i];
        }
        if (pos > 0) cursor = entries[filled - 1].id;
    }
}
