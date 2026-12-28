import .aoc.template;
import .matrix;
namespace day09;

type cid = i64; // Could be smaller
const symbols: u8[8] = "#.|-F7LJ";

fn _get_c2i() -> cid[256] {
    let c2i: cid[256] = [0; 256];
    for c, i: cid in symbols {
        c2i[c] = i;
    }
    c2i
}
const c2i = _get_c2i();

fn is(idx: cid, c: u8) -> bool {
    idx == c2i[c]
}

fn pprints(mat: const Matrix<cid>&) { // pprint clashes
    mat.pprint() { symbols[it % 8] };
}

const lurds = [ // What each symbol in the position looks like to the center
    [c2i['|'], c2i['.'], c2i['|'], c2i['-'], c2i['-'], c2i['|'], c2i['-'], c2i['|']],
    [c2i['-'], c2i['.'], c2i['|'], c2i['-'], c2i['|'], c2i['|'], c2i['-'], c2i['-']],
    [c2i['|'], c2i['.'], c2i['|'], c2i['-'], c2i['|'], c2i['-'], c2i['|'], c2i['-']],
    [c2i['-'], c2i['.'], c2i['|'], c2i['-'], c2i['-'], c2i['-'], c2i['|'], c2i['|']],
];
const J7FL = [c2i['J'], c2i['7'], c2i['F'], c2i['L']];

fn _get_i2ms() -> i64[8] {
    let i2ms = [0; 8];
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
const d4 = [IJ { 0, -1 }, IJ { -1, 0 }, IJ { 0, 1 }, IJ { 1, 0 }];

fn opposite(d: direction) -> direction {
    (d + 2) % 4
}

fn _get_i2ds() -> direction[..4][8] { // Where you can go next from each symbol
    let i2ds: direction[..4][8] = [[]; 8];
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
    let d2i2i: cid[6] = [0; 6];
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

fn get8(mat: const Matrix<cid>&, ij: IJ) -> cid {
    mat.get(ij) % 8
}

fn getx(mat: const Matrix<cid>&, ij: IJ) -> cid { // An extended matrix can avoid border checks
    let i = ij.i;
    let j = ij.j;
    if i < 0 || mat.m <= i || j < 0 || mat.n <= j {
        c2i['#']
    } else {
        mat.get8(ij)
    }
}

fn undamage_ij(mat: Matrix<cid>&, ij: IJ, lurd: cid[4], offset: cid = 0) { // Could the following 2 patterns be unified?
    // |-
    for d0, k in lurd[..2] {
        guard !d0.is('.');
        let d2 = lurd[k + 2];
        if d0 == d2 {
            mat.set(ij, d0 + offset);
            return true;
        }
    }
    // F7LJ
    for d0, k: direction in lurd {
        guard !d0.is('.');
        let d1 = lurd[(k + 1) % lurd.len];
        guard !d1.is('.');
        if d0 != d1 {
            mat.set(ij, J7FL[if d0.is('-') { k } else { k.opposite() }] + offset);
            return true;
        }
    }
    // No update
    false
}

fn undamage(mat: Matrix<cid>&, offset: cid = 0) {
    var ijs: IJ[>..] = [];
    for i in mat.m {
        for j in mat.n {
            let ij = IJ { i, j };
            if mat.get8(ij).is('.') {
                ijs.push(ij);
            }
        }
    }
    while ijs.len > 0 {
        let ijs_new: IJ[>..] = [];
        for ij in ijs {
            // Want to declare lurd as cid[4] with map() but couldn't
            guard mat.getx(ij).is('.');
            let lurd: cid[4] = [
                lurds[0][mat.getx(ij + d4[0])],
                lurds[1][mat.getx(ij + d4[1])],
                lurds[2][mat.getx(ij + d4[2])],
                lurds[3][mat.getx(ij + d4[3])],
            ];
            guard mat.undamage_ij(ij, lurd, offset);
            for d in d4 {
                ijs_new.push(ij + d);
            }
        }
        ijs = ijs_new.copy(); // Can we avoid copy()?
    }
}

fn forward(mat: const Matrix<cid>&, ij0: IJ, d0: direction) -> IJ, direction, matsize {
    var d = d0;
    var ij = ij0 + d4[d];
    var idx = mat.get8(ij);
    var step: matsize = 1;
    while !(ij == ij0 || idx.is('.')) {
        let d2 = i2ds[idx];
        match (d2.find_index() { it == d.opposite() }) {
            0 => { d = d2[1]; },
            1 => { d = d2[0]; },
            _ => { return ij0, -1, -1 }, // Could happen when mat is ill-defined
        }
        ij += d4[d];
        idx = mat.get8(ij);
        step++;
    }
    return ij, d, step;
}

enum Circuit { Full, Short, Unknown }

fn undamage_all(mat: Matrix<cid>&) {
    let steps = mat.a.fold(0 as matsize) { acc, idx => if idx.is('#') { acc } else { acc + 1 } };
    fn circuit_from_a_neighbor_of(mat: const Matrix<cid>&, ij0: IJ) -> Circuit {
        let ijs: IJ[..3] = [ij0];
        for d: direction in 4 { // Add those not immediately connected to ij0
            // Could be even shorter if the two ij1s are 2 steps away
            let ij1 = ij0 + d4[d];
            let idx = mat.getx(ij1);
            guard !(idx.is('#') || idx.is('.') || i2ds[idx].contains(d.opposite()));
            ijs.push(ij1);
        }
        for ij1 in ijs {
            let idx = mat.get8(ij1);
            let d1 = i2ds[idx][0];
            let ij, _, step = mat.forward(ij1, d1);
            if ij == ij1 {
                return if step == steps { Circuit.Full } else { Circuit.Short };
            }
        }
        Circuit.Unknown
    }
    recursive fn traverse(ij0: IJ, d0: direction, offset: cid) -> bool {
        // true iff an entire circuit has been made
        let ij, d, step = mat.forward(ij0, d0);
        if ij == ij0 {
            return step == steps;
        }
        let od = d.opposite();
        let ds: direction[..3] = [];
        for dd: direction in 4 {
            guard dd != od && i2ds[mat.getx(ij + d4[dd])].contains(dd.opposite());
            ds.push(dd);
        }
        for dd, k in ds {
            let o8 = offset + 8;
            mat.set(ij, d22i(od, dd) + o8);
            mat.undamage(o8);
            match mat.circuit_from_a_neighbor_of(ij) {
                Full => {
                    return true;
                },
                Short => {},
                Unknown => {
                    if traverse(ij, dd, o8) {
                        return true;
                    }
                },
            }
            // The following works instead of the match
            // if traverse(ij, dd, o8) {
            //     return true;
            // }
            guard k < ds.len - 1; // No need to clean mat if k == ds.len - 1
            for &jdx in mat.a {
                if jdx >= o8 {
                    jdx = c2i['.'];
                }
            }
        }
        false
    }
    // Assume the top-left is 'F'. Start there and go to the right
    traverse(IJ { 0, 0 }, 2, 0);
}

fn common(input: const u8[:], fill: bool) -> u8[>..] {
    let mat = input.read_matrix<cid>() { c2i[it] };
    mat.undamage();

    if fill {
        mat.undamage_all();
        for &idx in mat.a {
            idx %= 8;
        }
    }

    var ms = 0;
    var k = 0;
    for i in mat.m {
        for j in mat.n {
            ms += i2ms[mat.a[k]] * (1 + i + 1000 * j);
            k++;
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
