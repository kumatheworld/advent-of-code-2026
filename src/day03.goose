import .aoc.template;
import .utils;
namespace day03;

type matsize = i16;
struct Matrix<T> { const a: T[], const m: matsize, const n: matsize } // Editor complains: unknown type: T (goose)

fn read_matrix<T, F>(input: const u8[:]) -> Matrix<T> {
    let lines = input.trim();
    var a: T[>..]  = [];
    var m: matsize = 0;
    var n: matsize = 0;
    each_split(lines, '\n') {
        for c in it.trim() {
            a.push(F(c));
        }
        m += 1;
        n = it.len as matsize;
    }
    return Matrix<T> { a, m, n }
}

fn get(mat: const Matrix<T>&, i: const matsize, j: const matsize) -> T {
    return mat.a[mat.m * i + j];
}

fn part1(input: const u8[:]) -> u8[>..] {
    let mat = input.read_matrix<bool>() { it == '#' };
    var count = 0;
    for i in mat.m - 1 {
        for j in mat.n - 1 {
            if !mat.get(i, j) {
                continue;
            }
            for k in 1..min(mat.m - i, mat.n - j) {
                if mat.get(i + k, j) && mat.get(i, j + k) && mat.get(i + k, j + k) {
                    count++;
                }
            }
        }
    }
    return count.to_string();
}

fn part2(input: const u8[:]) -> u8[>..] {
    let mat = input.read_matrix<bool>() { it == '#' };
    var count = 0;
    for i in mat.m - 1 {
        for j in mat.n - 1 {
            if !mat.get(i, j) {
                continue;
            }
            for i1 in i + 1..min(mat.m, mat.n + i - j) {
                for j1 in max(0, j + i1 - mat.m + 1)..j + 1 {
                    if mat.get(i1, j1) && mat.get(i + j - j1, j + i1 - i) && mat.get(i1 + j - j1, j1 + i1 - i) {
                        count++;
                    }
                }
            }
        }
    }
    return count.to_string();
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
    let example11 = aoc::read_example(3, 11);
    let example12 = aoc::read_example(3, 12);
    let example13 = aoc::read_example(3, 13);
    let example14 = aoc::read_example(3, 14);
    let example15 = aoc::read_example(3, 15);
    let example16 = aoc::read_example(3, 16);
    let example17 = aoc::read_example(3, 17);
    let example18 = aoc::read_example(3, 18);
    t.check("part 2, example 11", part2(example11), "1");
    t.check("part 2, example 12", part2(example12), "1");
    t.check("part 2, example 13", part2(example13), "1");
    t.check("part 2, example 14", part2(example14), "1");
    t.check("part 2, example 15", part2(example15), "6");
    t.check("part 2, example 16", part2(example16), "6");
    t.check("part 2, example 17", part2(example17), "5");
    t.check("part 2, example 18", part2(example18), "196");
}
