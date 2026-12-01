// Advent of Code, day 1.

import dictionary;
import std;
import .aoc.template;
namespace day01;

struct Counter { id: i64, count: u64 }

fn common<F>(input: const u8[:]) -> u8[>..] {
    var d = dictionary<i64, u64> {};
    each_split(input.trim(), '\n') {
        let n, ok = it.trim().parse_int();
        let u = d.get(n);
        if u == null {
            d.insert(n, 1);
        } else {
            d.insert(n, u + 1);
        }
    };

    var c: Counter[>..] = [];
    d.each() { k, v =>
        c.push(Counter { k, v })
    }
    c.sort() { a, b => F(a, b) }

    var answer = [];
    answer.format(c[0].id * c[1].id * c[2].id);
    return answer;
}

fn part1(input: const u8[:]) -> u8[>..] {
    return common(input) { a, b => a.count > b.count }
}

fn part2(input: const u8[:]) -> u8[>..] {
    return common(input) { a, b => a.count < b.count }
}

// Checks against the examples in data/examples/01-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(1, 1);
    t.check("part 1, example 1", part1(example), "186276");
    t.check("part 2, example 1", part2(example), "193050");
}
