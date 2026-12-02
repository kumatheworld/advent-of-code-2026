// Advent of Code, day 2.

import dictionary;
import std;
import .aoc.template;
namespace day02;

const colors = "roygbv";

// Can dictionaries be initialized with items so the following would be unnecessary?
fn create_color2position() -> dictionary<u8, u8> {
    var d = dictionary<u8, u8> {};
    var i: u8 = 0; // Is there an equivalent to Python's enumerate()?
    for c in colors {
        d.insert(c, i);
        i++;
    }
    return d;
}

fn part1(input: const u8[:]) -> u8[>..] {
    let d = create_color2position();
    var dist = 0;
    var pos = 0;
    for c in input.trim() {
        let next = d.get(c);
        if next != null {
            dist += (next - pos - 1) % d.count + 1;
            pos = next;
        }
    }

    var answer = [];
    answer.format(dist);
    return answer;
}

fn part2(input: const u8[:]) -> u8[>..] {
    var counter = dictionary<u8, u16> {};
    for c in colors {
        counter.insert(c, 0);
    }
    for c in input.trim() {
        let count = counter.get(c);
        if count != null {
            counter.insert(c, count + 1);
        }
    }

    var dist = 0;
    var last_nonzero = 0;
    for i in colors.len {
        let idx = (colors.len - i) % colors.len; // order the colors like "roygbv" -> "rvbgyo"
        let count = counter.get(colors[idx]);
        if count != null {
            dist += colors.len * count;
            if count != 0 {
                last_nonzero = i;
            }
        }
    }
    dist -= last_nonzero;

    var answer = [];
    answer.format(dist);
    return answer;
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
    let example5 = aoc::read_example(2, 5);
    let example6 = aoc::read_example(2, 6);
    let example7 = aoc::read_example(2, 7);
    let example8 = aoc::read_example(2, 8);
    t.check("part 2, example 5", part2(example5), "32");
    t.check("part 2, example 6", part2(example6), "33");
    t.check("part 2, example 7", part2(example7), "55");
    t.check("part 2, example 8", part2(example8), "103");
}
