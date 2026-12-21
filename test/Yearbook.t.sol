// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Meridian} from "../src/Meridian.sol";
import {Honours} from "../src/awards/Selection.sol";

contract YearbookTest {
    Meridian desk = new Meridian();

    function draw(uint8 game) private {
        desk.play(game, new bytes(48));
        desk.publish(game);
    }

    function testEmptyEdition() public view {
        Honours memory page = desk.honours(0, 0);
        require(page.laureate == 0 && page.retained == 0 && page.closing == 0);
    }

    function testIncompleteField() public {
        draw(1);
        for (uint8 n = 1; n <= 96; ++n) {
            desk.file(n, 1, 1);
        }
        Honours memory page = desk.honours(96, 96);
        require(page.laureate == 0 && page.legs[0] == 0);
    }

    function testYearbook() public {
        draw(1);
        draw(2);
        draw(3);
        for (uint8 n = 1; n <= 96; ++n) {
            desk.file(n, 1, (n - 1) % 3 + 1);
        }
        Honours memory page = desk.honours(96, 96);
        require(page.retained == 18 && page.closing == 18 && page.laureate == 1);
        desk.erase(34, 2);
        require(desk.honours(96, 97).laureate == 0);
        desk.file(34, 3, 1);
        desk.erase(1, 2);
        Honours memory copy = desk.honours(96, 98);
        require(keccak256(abi.encode(copy)) == keccak256(abi.encode(page)));
    }

    function testRevisedTour() public {
        bytes memory tape = new bytes(48);
        tape[45] = 0x01;
        tape[46] = 0x01;
        tape[47] = 0x01;
        for (uint8 g = 1; g <= 15; ++g) {
            desk.play(g, tape);
            desk.publish(g);
        }
        for (uint8 i = 1; i <= 96; ++i) {
            desk.file(i, 1, (i - 1) % 15 + 1);
        }
        desk.file(6, 2, 1);
        desk.file(81, 2, 15);
        Honours memory page = desk.honours(96, 98);
        require(page.retained == 42 && page.closing == 48 && page.laureate == 1);
        uint8[6] memory expected = [uint8(1), 7, 3, 6, 4, 5];
        require(keccak256(abi.encode(expected)) == keccak256(abi.encode(page.legs)));
    }
}
