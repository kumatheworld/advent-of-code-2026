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
    return true;
}

fn part1(input: const u8[:]) -> u8[>..] {
    var count = 0;
    input.trim().each_split('\n') {
        let line = it.trim();
        for stride in 1..line.len + 1 {
            if stride.is_feasible(line) {
                count += stride;
                break;
            }
        }
    }
    return count.to_string();
}

fn part2(input: const u8[:]) -> u8[>..] {
    var count = 0;
    var line: u8[>..] = "";
    input.trim().each_split('\n') {
        line.append(it.trim());
    }
    for stride in 1..line.len + 1 {
        if stride.is_feasible(line) {
            return stride.to_string();
        }
    }
    return "";
}

// Checks against the examples in data/examples/04-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(4, 1);
    t.check("part 1, example 1", part1(example1), "16");
    let example2 = aoc::read_example(4, 2);
    t.check("part 2, example 2", part2(example2), "16");
}
