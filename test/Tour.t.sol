// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;
import {Meridian} from "../src/Meridian.sol";
import {Run} from "../src/tour/Run.sol";
import {Pass} from "../src/tour/Passport.sol";
import {Row} from "../src/tour/Field.sol";

contract TourTest {
    Meridian league = new Meridian();

    function draw(uint8 game) private {
        league.play(game, new bytes(48));
        league.publish(game);
    }

    function testOpeningDay() public {
        draw(1);
        draw(2);
        draw(3);
        for (uint8 i = 1; i <= 3; ++i) {
            league.file(i, 1, i);
        }
        Row[6] memory rows = league.cup(3);
        for (uint8 i; i < 6; ++i) {
            require(rows[i].club == i + 1 && rows[i].played == 1);
            require(rows[i].points == 1 && rows[i].field == 0);
        }
        require(league.champion() == 0);
    }

    function testDesk() public {
        draw(1);
        league.file(5, 2, 1);
        league.remove(1);
        league.erase(5, 1);
        require(league.edition() == 1);
        league.erase(5, 3);
        require(league.image(5, 1).left == 6);
        require(league.image(5, 2).game == 0);
    }

    function testClubVisit() public {
        draw(1);
        league.file(1, 1, 1);
        league.review(1, 12, 1, 7);
        league.file(4, 1, 1);
        league.file(6, 1, 1);
        Pass memory p = league.passport(1, 6);
        require(p.count == 3 && p.points == 7 && p.varieties == 1);
        Run memory r = league.sequence(1, 6, 3);
        require(r.games == 3 && r.tail == 2 && r.start == 2);
    }

    function testClosingDay() public {
        draw(1);
        draw(2);
        draw(3);
        for (uint8 i = 1; i <= 96; ++i) {
            league.file(i, 1, (i - 1) % 3 + 1);
        }
        require(league.champion() == 1);
    }
}
