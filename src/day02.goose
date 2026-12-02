// Advent of Code, day 2.

import std;
import .aoc.template;
namespace day02;

fn part1(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/02-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(2, 1);
    let example2 = aoc::read_example(2, 2);
    let example3 = aoc::read_example(2, 3);
    let example4 = aoc::read_example(2, 4);
    t.check("part 1, example 1", part1(example1), "16");
    t.check("part 1, example 2", part1(example2), "11");
    t.check("part 1, example 3", part1(example3), "30");
    t.check("part 1, example 4", part1(example4), "35");
    t.check("part 2, example 1", part2(example1), "");
}
