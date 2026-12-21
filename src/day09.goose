import .aoc.template;
import .utils;
namespace day09;

type cid = i8;
fn _get_c2i() -> cid[256] {
    var c2i: cid[256] = [0; 256];
    for c, i in "#.|-F7LJ" {
        c2i[c] = i as cid;
    }
    c2i
}
const c2i = _get_c2i();
const left = "|.|--|-|".map() { c2i[it] };
const up = "-.|-||--".map() { c2i[it] };
const right = "|.|-|-|-".map() { c2i[it] };
const down = "-.|---||".map() { c2i[it] };
const J7FL = "J7FL".map() { c2i[it] };

fn _get_i2ms() -> i64[8] {
    var i2ms = [0; 8];
    i2ms[c2i['|']] = 2;
    i2ms[c2i['-']] = 3;
    i2ms[c2i['F']] = 5;
    i2ms[c2i['7']] = 7;
    i2ms[c2i['L']] = 11;
    i2ms[c2i['J']] = 13;
    i2ms
}
const i2ms = _get_i2ms();

type direction = i8; // left, up, right, bottom
const di: matsize[4] = [0, -1, 0, 1];
const dj: matsize[4] = [-1, 0, 1, 0];

fn _get_i2ds() -> direction[..4][8] { // Where you can go next from each symbol
    var i2ds: direction[..4][8] = [[]; 8];
    i2ds[c2i['#']] = [];
    i2ds[c2i['.']] = [0, 1, 2, 3];
    i2ds[c2i['|']] = [1, 3];
    i2ds[c2i['-']] = [0, 2];
    i2ds[c2i['F']] = [2, 3];
    i2ds[c2i['7']] = [0, 3];
    i2ds[c2i['L']] = [1, 2];
    i2ds[c2i['J']] = [0, 1];
    i2ds
}
const i2ds = _get_i2ds();

fn _get_d2i2i() -> cid[6] { // Where you can go next from each symbol
    var d2i2i: cid[6] = [0; 6];
    for idx, i in "J-7L|F" {
        d2i2i[i] = c2i[idx];
    }
    d2i2i
}
const _d2i2i = _get_d2i2i();
fn d22i(od: direction, dd: direction) -> cid {
    let dad = od + dd;
    let d2i = if min(od, dd) == 0 { dad - 1 } else { dad };
    _d2i2i[d2i]
}

fn common(input: const u8[:], circuit: bool) -> u8[>..] {
    var mat = input.read_matrix<cid>() { c2i[it] };

    fn tile(i: matsize, j: matsize) -> cid { // Maybe it's better if we build an extended matrix
        if i < 0 || mat.m <= i || j < 0 || mat.n <= j {
            c2i['#']
        } else {
            mat.get(i, j)
        }
    }

    fn update(i: matsize, j: matsize, idx: cid) {
        mat.a[mat.m * i + j] = idx;
    }
    var updated = true;

    while updated {
        updated = false;
        for i in mat.m {
            for j in mat.n {
                guard mat.get(i, j) == c2i['.']; // Maybe it's faster to keep the list of indices of '.'s
                let lurd: cid[4] = [
                    left[tile(i, j - 1)],
                    up[tile(i - 1, j)],
                    right[tile(i, j + 1)],
                    down[tile(i + 1, j)],
                ];
                // The following could be more elegant
                for d0, k in lurd[..2] {
                    guard d0 != c2i['.'];
                    let d2 = lurd[k + 2];
                    if d0 == d2 {
                        update(i, j, d0);
                        updated = true;
                        break;
                    }
                }
                for d0, k in lurd {
                    guard d0 != c2i['.'];
                    let d1 = lurd[(k + 1) % lurd.len];
                    guard d1 != c2i['.'];
                    if d0 != d1 {
                        update(i, j, J7FL[if d0 == c2i['-'] { k } else { (k + 2) % lurd.len }]);
                        updated = true;
                        break;
                    }
                }
            }
        }
    }

    if circuit {
        // Assume the top-left is 'F'. Start there and go to the right
        const si: matsize   = 0;
        const sj: matsize   = 0;
        const sd: direction = 2;
        let steps = mat.a.fold(0 as matsize) { acc, idx => if idx == c2i['#'] { acc } else { acc + 1 } };
        recursive fn traverse(i: matsize, j: matsize, d: direction, step: matsize) -> bool {
            // true iff the complete circuit has been made
            if i == si && j == sj && step > 0 {
                return step == steps;
            }
            let ii = i + di[d];
            let jj = j + dj[d];
            let idx = tile(ii, jj);
            let od = (d + 2) % 4; // Opposite of d
            i2ds[idx].contains(od) && ({
                for dd in i2ds[idx] {
                    guard dd != od;
                    if idx == c2i['.'] {
                        update(ii, jj, d22i(od, dd));
                    }
                    if traverse(ii, jj, dd, step + 1) {
                        return true;
                    }
                    if idx == c2i['.'] {
                        update(ii, jj, c2i['.']);
                    }
                }
                false
            })
        }
        traverse(si, sj, sd, 0);
    }

    var ms = 0;
    var idx = 0;
    for i in mat.m {
        for j in mat.n {
            ms += i2ms[mat.a[idx]] * (1 + i + 1000 * j);
            idx++;
        }
    }
    str(ms)
}

fn part1(input: const u8[:]) -> u8[>..] {
    common(input, false)
}

fn part2(input: const u8[:]) -> u8[>..] {
    common(input, true)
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
