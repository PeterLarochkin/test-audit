// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

struct Fixture {
    uint8 week;
    uint8 home;
    uint8 away;
}

struct Heat {
    uint8 points;
    uint8 ribbon;
    uint8 wind;
}

struct Board {
    uint8 home;
    uint8 away;
    uint8 homeKinds;
    uint8 awayKinds;
    uint8 leader;
}

struct Standing {
    uint8 club;
    uint8 played;
    uint8 points;
    uint8 scored;
    uint8 conceded;
    uint8 mini;
}

struct Form {
    uint8 wins;
    uint8 draws;
    uint8 losses;
    uint8 currentRun;
    uint8 longestRun;
}

enum Action {
    Publish,
    Amend,
    Remove
}

struct Entry {
    uint16 id;
    uint8 game;
    Action action;
    Board snapshot;
}
