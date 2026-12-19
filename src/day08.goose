import .aoc.template;
namespace day08;

extern "c" { // Why do we need this here while we didn't need it in day07.goose?
    fn sqrt(x: f64) -> f64;
}

fn common(input: const u8[:], offset) -> u8[>..] {
    let lines = input.split('\n');
    var _, seed, _ = lines[0].split_once(": ");
    let _, ss, _ = lines[1].split_once(": ");
    let _, ls, _ = lines[2].split_once(": ");
    var s: u8[>..] = seed;
    let start = offset - seed.len + ss.parse_int() - 1;
    let end = start + ls.parse_int();

    recursive fn at(n: i64) -> u8 { // index is 0 right after seed
        if n < 0 {
            seed[n + seed.len]
        } else {
            let i = ((sqrt(8 * n + 1) - 1) / 2) as i64; // Could have a rounding error
            at(i * (i + 5) / 2 - n - seed.len) // 2*i - (n-i(i+1)/2) - seed.len
        }
    }

    var pw: u8[>..] = "";
    for j in start..end {
        pw.push(at(j));
    }
    pw
}

fn part1(input: const u8[:]) -> u8[>..] {
    common(input, 0)
}

fn part2(input: const u8[:]) -> u8[>..] {
    common(input, 100000000000000)
}

// Checks against the examples in data/examples/08-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(8, 1);
    t.check("part 1, example 1", part1(example1), "dceacbed");
    t.check("part 2, example 1", part2(example1), "edebcaac");
}
