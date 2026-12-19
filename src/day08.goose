import .aoc.template;
namespace day08;

fn part1(input: const u8[:]) -> u8[>..] {
    let lines = input.split('\n');
    var _, seed, _ = lines[0].split_once(": ");
    let _, ss, _ = lines[1].split_once(": ");
    let _, ls, _ = lines[2].split_once(": ");
    var s: u8[>..] = seed;
    let start = ss.parse_int() - 1;
    let end = start + ls.parse_int();

    var i = 0;
    while s.len < end {
        s[i..2 * i + 1].each_rev() { s.push(it); };
        i++;
    }

    s[start..end]
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/08-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(8, 1);
    t.check("part 1, example 1", part1(example1), "dceacbed");
    t.check("part 2, example 1", part2(example1), "edebcaac");
}
