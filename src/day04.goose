import .aoc.template;
import .utils;
namespace day04;

fn is_feasible(stride: i64, line: u8[:]) -> bool {
    for initial in stride {
        var c0 = '?';
        each_step(initial, line.len, stride) {
            let c = line[it];
            if c0 == '?' {
                c0 = c;
            }
            if c != '?' && c != c0 {
                return false;
            }
        }
    }
    true
}

fn min_instructions(line: u8[:]) -> i64 {
    for stride in 1..line.len {
        if stride.is_feasible(line) {
            return stride;
        }
    }
    line.len
}

fn part1(input: const u8[:]) -> u8[>..] {
    var count = 0;
    str(input.trim().split('\n').fold(0) { acc, line => acc + min_instructions(line.trim()) })
}

fn part2(input: const u8[:]) -> u8[>..] {
    var line: u8[>..] = "";
    input.trim().each_split('\n') { // Can we use fold()?
        line.append(it.trim());
    }
    min_instructions(line).str()
}

// Checks against the examples in data/examples/04-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(4, 1);
    t.check("part 1, example 1", part1(example1), "16");
    let example2 = aoc::read_example(4, 2);
    t.check("part 2, example 2", part2(example2), "16");
}
