// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;
import {Circuit} from "../src/Circuit.sol";
import {Fixture, Board, Standing, Entry, Action, Form} from "../src/Types.sol";

contract ExamplesTest {
    Circuit private league = new Circuit();

    function testSchedule() public view {
        bool[7][7] memory paired;
        for (uint8 week = 1; week <= 5; ++week) {
            bool[7] memory booked;
            for (uint8 i = 1; i <= 3; ++i) {
                Fixture memory f = league.fixture((week - 1) * 3 + i);
                require(f.week == week && f.home != f.away);
                require(!booked[f.home] && !booked[f.away]);
                require(!paired[f.home][f.away]);
                paired[f.home][f.away] = true;
                paired[f.away][f.home] = true;
                booked[f.home] = true;
                booked[f.away] = true;
            }
        }
    }

    function testSplitPackets() public {
        league.play(1, hex"0001");
        league.play(2, hex"01010101");
        league.play(1, hex"010000");
        (uint8 finished, uint8 pending) = league.progress(1);
        require(finished == 1 && pending == 1);
        Board memory b = league.board(1);
        require(b.home == 3 && b.away == 0 && b.leader == 1);
        require(league.favorite(1, 2) == 3);
    }

    function testRevisionStream() public {
        league.play(2, new bytes(4));
        league.review(2, 1, 5, 15);
        league.review(2, 1, 9, 6);
        league.review(2, 1, 6, 8);
        require(league.board(2).home == 3);
    }

    function testDrawAndWithdrawal() public {
        league.play(1, new bytes(48));
        league.publish(1);
        league.publish(1);
        Standing[] memory rows = league.standings(1);
        require(rows[0].club == 1 && rows[0].points == 1 && rows[0].mini == 1);
        require(rows[1].club == 2 && rows[1].points == 1);
        Form memory f = league.form(1, 1);
        require(f.draws == 1 && f.wins == 0 && f.losses == 0);
        league.remove(1);
        league.remove(1);
        require(league.form(1, 1).draws == 0 && !league.published(1));
        (Entry[] memory tape, uint16 cursor) = league.news(1, 0, 5);
        require(tape.length == 1 && cursor == 0);
        require(tape[0].id == 2 && tape[0].action == Action.Remove);
        require(tape[0].snapshot.home == 6 && tape[0].snapshot.away == 6);
    }

    function testLiveRibbonTieBreak() public {
        league.play(3, new bytes(28));
        Board memory b = league.board(3);
        require(b.home == 6 && b.away == 6);
        require(b.homeKinds == 2 && b.awayKinds == 2 && b.leader == 0);
    }
}
