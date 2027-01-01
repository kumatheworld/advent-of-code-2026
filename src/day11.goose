import .aoc.template;
namespace day11;

fn part1(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/11-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(11, 1);
    t.check("part 1, example 1", part1(example1), "3545");
    t.check("part 2, example 1", part2(example1), "");
}
