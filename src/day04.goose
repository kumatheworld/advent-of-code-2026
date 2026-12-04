import dictionary;
import .aoc.template;
import .utils;
namespace day04;

const colors = "roygbv";

fn is_feasible(stride: i64, line: u8[:]) -> bool {
    var one_hot = dictionary<u8, i8> {};
    one_hot.insert('?', -1);
    for c, i in colors {
        one_hot.insert(c, 1 << i);
    }

    var line_bits = [];
    for c in line {
        let bits = one_hot.get(c);
        if bits == null {
            abort(str("unknown letter: ", c));
        }
        line_bits.push(bits);
    }

    for initial in stride {
        var c = -1;
        each_step(initial, line.len, stride) {
            c &= line_bits[it];
            if c == 0 {
                return false;
            }
        }
    }

    return true;
}

fn min_instructions(line: u8[:]) -> i64 {
    for stride in 1..line.len {
        if stride.is_feasible(line) {
            return stride;
        }
    }
    return line.len;
}

fn part1(input: const u8[:]) -> u8[>..] {
    var count = 0;
    input.trim().each_split('\n') {
        count += min_instructions(it.trim());
    }
    return count.str();
}

fn part2(input: const u8[:]) -> u8[>..] {
    var line: u8[>..] = "";
    input.trim().each_split('\n') {
        line.append(it.trim());
    }
    return min_instructions(line).str();
}

// Checks against the examples in data/examples/04-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(4, 1);
    t.check("part 1, example 1", part1(example1), "16");
    let example2 = aoc::read_example(4, 2);
    t.check("part 2, example 2", part2(example2), "16");
}
