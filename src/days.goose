// Generated from the modules in src/ by src/aoc/registry.goose: do not edit.
// goose aoc.goose rewrites it whenever a day is added or removed.

import .aoc.template;

namespace days;

// The days with a solution, in order.
let ALL: i64[] = [];

// Runs `part` of `day` on `input`. False if there is no such day.
fn solve(day: i64, part: i64, input: const u8[:], out: u8[>..]&) -> bool {
    match day {
        _ => { return false; },
    }
    return true;
}

// Runs the tests of `day`. False if there is no such day.
fn test(day: i64, t: aoc::Tests&) -> bool {
    match day {
        _ => { return false; },
    }
    return true;
}
