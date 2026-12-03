import .aoc.template;
namespace day03;

fn part1(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/03-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(3, 1);
    let example2 = aoc::read_example(3, 2);
    let example3 = aoc::read_example(3, 3);
    let example4 = aoc::read_example(3, 4);
    let example5 = aoc::read_example(3, 5);
    let example6 = aoc::read_example(3, 6);
    let example7 = aoc::read_example(3, 7);
    let example8 = aoc::read_example(3, 8);
    let example9 = aoc::read_example(3, 9);
    let example10 = aoc::read_example(3, 10);
    t.check("part 1, example 1", part1(example1), "1");
    t.check("part 1, example 2", part1(example2), "1");
    t.check("part 1, example 3", part1(example3), "1");
    t.check("part 1, example 4", part1(example4), "1");
    t.check("part 1, example 5", part1(example5), "2");
    t.check("part 1, example 6", part1(example6), "2");
    t.check("part 1, example 7", part1(example7), "2");
    t.check("part 1, example 8", part1(example8), "2");
    t.check("part 1, example 9", part1(example9), "5");
    t.check("part 1, example 10", part1(example10), "30");
    t.check("part 2, example 1", part2(example1), "");
}
