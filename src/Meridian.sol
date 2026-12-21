// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Circuit} from "./Circuit.sol";
import {Fixture, Board} from "./Types.sol";
import {Calendar} from "./season/Calendar.sol";
import {Card} from "./tour/Card.sol";
import {Registry} from "./tour/Registry.sol";
import {Pass, Passport} from "./tour/Passport.sol";
import {Album} from "./tour/Album.sol";
import {Relay} from "./tour/Relay.sol";
import {Sequence, Run} from "./tour/Run.sol";
import {Cup} from "./tour/Cup.sol";
import {Row} from "./tour/Field.sol";

import {Judges} from "./awards/Judges.sol";
import {Selection, Honours, Matrix, Matching} from "./awards/Selection.sol";
import {Assignment} from "./awards/Assignment.sol";
import {Order} from "./awards/Order.sol";

contract Meridian is Circuit {
    Registry.Index private tour;

    function snapshot(uint8 game) private view returns (Card memory c) {
        require(published[game]);
        Fixture memory f = Calendar.fixture(game);
        Board memory b = board(game);
        c.game = game;
        c.home = f.home;
        c.away = f.away;
        c.left = b.home;
        c.right = b.away;
        c.leader = b.leader;
        c.silkH = heat(game, 11).ribbon;
        c.silkA = heat(game, 12).ribbon;
        c.kindsH = b.homeKinds;
        c.kindsA = b.awayKinds;
    }

    function file(uint8 stop, uint16 serial, uint8 game) external recordAction {
        Registry.replace(tour, stop, serial, snapshot(game));
    }

    function erase(uint8 stop, uint16 serial) external recordAction {
        Card memory empty;
        Registry.replace(tour, stop, serial, empty);
    }

    function edition() external view returns (uint16) {
        return tour.album.latest;
    }

    function image(uint8 stop, uint16 number) external view returns (Card memory) {
        return Album.read(tour.album, stop, number);
    }

    function check(uint8 club, uint8 through) private pure {
        Calendar.checkClub(club);
        Album.checkStop(through);
    }

    function passport(uint8 club, uint8 through) external view returns (Pass memory) {
        check(club, through);
        return Passport.collect(tour.album, club, through);
    }

    function sequence(uint8 club, uint8 through, uint16 number) external view returns (Run memory) {
        check(club, through);
        return Sequence.at(tour.album, club, through, number);
    }

    function cup(uint8 through) external view returns (Row[6] memory) {
        Album.checkStop(through);
        return Cup.table(tour.album, through);
    }

    function champion() external view returns (uint8) {
        return Relay.crown(tour.album);
    }

    function honours(uint16 opening, uint16 closing) external view returns (Honours memory result) {
        Matrix memory sheet = Judges.sheet(tour.album, opening, closing);
        if (sheet.order[1] == 0) return result;
        Matching memory seats = Assignment.solve(sheet);
        if (!Order.settle(sheet, seats)) return result;
        return Selection.describe(sheet, seats);
    }
}
