import .aoc.template;
import .utils;
namespace day09;

fn get_c2i() -> i64[256] {
    var c2i = [0; 256];
    c2i['|'] = 2;
    c2i['-'] = 3;
    c2i['F'] = 5;
    c2i['7'] = 7;
    c2i['L'] = 11;
    c2i['J'] = 13;
    c2i
}
const c2i = get_c2i();

fn part1(input: const u8[:]) -> u8[>..] {
    var mat = input.read_matrix<u8>() { it };

    fn tile(i: matsize, j: matsize) { // Maybe it's better if we build an extended matrix
        if i < 0 || mat.m <= i || j < 0 || mat.n <= j {
            '#'
        } else {
            mat.at(i, j)
        }
    }

    var updated = true;
    fn update(i: matsize, j: matsize, c: u8) {
        mat.a[mat.m * i + j] = c;
        updated = true;
    }
    const corners = "J7FL";

    while updated {
        updated = false;
        for i in mat.m {
            for j in mat.n {
                guard mat.at(i, j) == '.'; // Maybe it's faster to keep the list of indices of '.'s
                let lurd: u8[4] = [ // left, up, right, down
                    // Maybe the matches should be replaced by dictionary lookups or array accesses
                    match tile(i, j - 1) {
                        '-', 'F', 'L' => '-',
                        '.' => '.',
                        _ => '|',
                    }, match tile(i - 1, j) {
                        '|', 'F', '7' => '|',
                        '.' => '.',
                        _ => '-',
                    }, match tile(i, j + 1) {
                        '-', '7', 'J' => '-',
                        '.' => '.',
                        _ => '|',
                    }, match tile(i + 1, j) {
                        '|', 'L', 'J' => '|',
                        '.' => '.',
                        _ => '-',
                    },
                ];
                // The following could be more elegant
                for d0, k in lurd[..2] {
                    guard d0 != '.';
                    let d2 = lurd[k + 2];
                    if d0 == d2 {
                        update(i, j, d0);
                        break;
                    }
                }
                for d0, k in lurd {
                    guard d0 != '.';
                    let d1 = lurd[(k + 1) % lurd.len];
                    guard d1 != '.';
                    if d0 != d1 {
                        update(i, j, corners[if d0 == '-' { k } else { (k + 2) % lurd.len }]);
                        break;
                    }
                }
            }
        }
    }

    var ms = 0;
    var idx = 0;
    for i in mat.m {
        for j in mat.n {
            ms += c2i[mat.a[idx]] * (1 + i + 1000 * j);
            idx++;
        }
    }
    str(ms)
}

fn part2(input: const u8[:]) -> u8[>..] {
    return aoc::unsolved();
}

// Checks against the examples in data/examples/09-N.txt.
// Fill in the expected answers as you read the puzzle.
fn tests(t: aoc::Tests&) {
    let example1 = aoc::read_example(9, 1);
    let example2 = aoc::read_example(9, 2);
    let example3 = aoc::read_example(9, 3);
    t.check("part 1, example 1", part1(example1), "290521");
    t.check("part 1, example 2", part1(example2), "50104");
    t.check("part 1, example 3", part1(example3), "1853455");
    t.check("part 2, example 1", part2(example1), "662985");
    t.check("part 2, example 2", part2(example2), "50104");
    t.check("part 2, example 3", part2(example3), "2663193");
}
