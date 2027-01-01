import .aoc.template;
namespace day11;

fn process_instruction(acc: i64&, words: const u8[:][:]) {
    match words[3][0] {
        '+' => { acc += words[4].parse_int(); },
        '-' => { acc = words[2].parse_int() - acc; },
        _ => { abort(str("Unexpected instruction: ", words)) },
    }
}

fn part1(input: const u8[:]) -> u8[>..] {
    var acc = 2026;
    input.trim().each_split('\n') {
        let words = it.words();
        match words.len {
            5 => { match words[3][0] {
                '+' => { acc += words[4].parse_int(); },
                '-' => { acc = words[2].parse_int() - acc; },
                _ => { abort(str("Unexpected instruction: ", it)) },
            } },
            9 => { match words[7][0] {
                '<' => { if acc < words[8].parse_int() { acc.process_instruction(words) } },
                '>' => { if acc > words[8].parse_int() { acc.process_instruction(words) } },
                _ => { abort(str("Unexpected conditional expression: ", it)) },
            } },
            _ => { abort(str("Unexpected expression: ", it)) },
        }
    }
    str(acc)
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/11-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(11, 1);
    t.check("part 1, example 1", part1(example1), "3545");
    t.check("part 2, example 1", part2(example1), "40");
}
