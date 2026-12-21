// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {Board, Fixture, Standing, Heat, Form, Action, Entry} from "./Types.sol";
import {Scoring} from "./game/Scoring.sol";
import {Tape} from "./game/Tape.sol";
import {Book} from "./season/Book.sol";
import {Ranking} from "./season/Ranking.sol";
import {Trends} from "./season/Trends.sol";
import {Calendar} from "./season/Calendar.sol";
import {Bulletin} from "./display/Bulletin.sol";

contract Circuit {
    using Tape for Tape.Race;
    using Scoring for Tape.Race;

    error NotOperator();
    error SessionComplete();

    address public immutable OPERATOR = msg.sender;
    uint16 public constant MAX_ACTIONS = 512;
    uint16 public actions;

    modifier recordAction() {
        beginAction();
        _;
    }

    function beginAction() private {
        if (msg.sender != OPERATOR) revert NotOperator();
        if (actions >= MAX_ACTIONS) revert SessionComplete();
        ++actions;
    }

    mapping(uint8 => Tape.Race) private games;
    mapping(uint8 => bool) public published;
    Book.Season private season;
    Bulletin.Feed private feed;

    function fixture(uint8 game) external pure returns (Fixture memory) {
        return Calendar.fixture(game);
    }

    function play(uint8 game, bytes calldata paces) external recordAction {
        Calendar.fixture(game);
        games[game].append(paces);
    }

    function progress(uint8 game) external view returns (uint8 finished, uint8 pending) {
        Calendar.fixture(game);
        return (games[game].finished, games[game].pending);
    }

    function heat(uint8 game, uint8 number) public view returns (Heat memory) {
        Calendar.fixture(game);
        require(number > 0 && number <= games[game].finished);
        return games[game].results[number - 1];
    }

    function board(uint8 game) public view returns (Board memory) {
        Calendar.fixture(game);
        return games[game].board();
    }

    function favorite(uint8 game, uint8 side) external view returns (uint8) {
        Calendar.fixture(game);
        return games[game].favorite(side);
    }

    function review(uint8 game, uint8 number, uint16 revision, uint8 pattern) external recordAction {
        Fixture memory f = Calendar.fixture(game);
        require(number > 0);
        bool changed = games[game].correct(number - 1, revision, pattern);
        if (changed && published[game]) record(f, game, Action.Amend);
    }

    function publish(uint8 game) external recordAction {
        Fixture memory f = Calendar.fixture(game);
        require(games[game].finished == Tape.LENGTH);
        if (published[game]) return;
        published[game] = true;
        record(f, game, Action.Publish);
    }

    function record(Fixture memory f, uint8 game, Action action) private {
        Board memory b = games[game].board();
        Book.post(season, f, b);
        Bulletin.add(feed, game, action, b);
    }

    function remove(uint8 game) external recordAction {
        Fixture memory f = Calendar.fixture(game);
        if (!published[game]) return;
        published[game] = false;
        Book.remove(season, f);
        Bulletin.add(feed, game, Action.Remove, games[game].board());
    }

    function standings(uint8 through) external view returns (Standing[] memory) {
        return Ranking.table(season, through);
    }

    function form(uint8 club, uint8 through) external view returns (Form memory) {
        return Trends.form(season, club, through);
    }

    function news(uint8 club, uint16 before, uint8 limit)
        external
        view
        returns (Entry[] memory entries, uint16 cursor)
    {
        return Bulletin.page(feed, club, before, limit);
    }
}
