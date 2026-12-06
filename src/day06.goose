import .aoc.template;
namespace day06;

fn part1(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/06-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example = aoc::read_example(6, 1);
    t.check("part 1, example 1", part1(example), "6");
    t.check("part 2, example 1", part2(example), "");
}
