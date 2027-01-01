// Generated from the modules in src/ by src/aoc/registry.goose: do not edit.
// goose aoc.goose rewrites it whenever a day is added or removed.

import .aoc.template;
import .day01;
import .day02;
import .day03;
import .day04;
import .day05;
import .day06;
import .day07;
import .day08;
import .day09;
import .day10;
import .day11;

namespace days;

// The days with a solution, in order.
let ALL: i64[] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];

// Runs `part` of `day` on `input`. False if there is no such day.
fn solve(day: i64, part: i64, input: const u8[:], out: u8[>..]&) -> bool {
    match day {
        1 => {
            if part == 1 { out.append(day01::part1(input)); } else { out.append(day01::part2(input)); }
        },
        2 => {
            if part == 1 { out.append(day02::part1(input)); } else { out.append(day02::part2(input)); }
        },
        3 => {
            if part == 1 { out.append(day03::part1(input)); } else { out.append(day03::part2(input)); }
        },
        4 => {
            if part == 1 { out.append(day04::part1(input)); } else { out.append(day04::part2(input)); }
        },
        5 => {
            if part == 1 { out.append(day05::part1(input)); } else { out.append(day05::part2(input)); }
        },
        6 => {
            if part == 1 { out.append(day06::part1(input)); } else { out.append(day06::part2(input)); }
        },
        7 => {
            if part == 1 { out.append(day07::part1(input)); } else { out.append(day07::part2(input)); }
        },
        8 => {
            if part == 1 { out.append(day08::part1(input)); } else { out.append(day08::part2(input)); }
        },
        9 => {
            if part == 1 { out.append(day09::part1(input)); } else { out.append(day09::part2(input)); }
        },
        10 => {
            if part == 1 { out.append(day10::part1(input)); } else { out.append(day10::part2(input)); }
        },
        11 => {
            if part == 1 { out.append(day11::part1(input)); } else { out.append(day11::part2(input)); }
        },
        _ => { return false; },
    }
    return true;
}

// Runs the tests of `day`. False if there is no such day.
fn test(day: i64, t: aoc::Tests&) -> bool {
    match day {
        1 => { day01::tests(t); },
        2 => { day02::tests(t); },
        3 => { day03::tests(t); },
        4 => { day04::tests(t); },
        5 => { day05::tests(t); },
        6 => { day06::tests(t); },
        7 => { day07::tests(t); },
        8 => { day08::tests(t); },
        9 => { day09::tests(t); },
        10 => { day10::tests(t); },
        11 => { day11::tests(t); },
        _ => { return false; },
    }
    return true;
}
