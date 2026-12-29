import dictionary;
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

fn pprints(mat: const Matrix<cid>&, lo: IJ = IJ { 0, 0 }, hi: IJ = IJ { -1, -1 }) { // pprint clashes
    mat.pprint(lo, hi) { symbols[it % 8] };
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
fn d22i(d0: direction, d1: direction) -> cid {
    let dd = d0 + d1;
    let d2i = if min(d0, d1) == 0 { dd - 1 } else { dd };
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

fn undamage_from(mat: Matrix<cid>&, ijs: IJ[>..]&, offset: cid = 0) { // ijs's type doesn't look good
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
    mat.undamage_from(ijs, offset);
}

enum Circuit { Full, Short, Unknown }

fn forward(mat: const Matrix<cid>&, ij0: IJ, d0: direction, steps: matsize) -> Circuit {
    var d = d0;
    var ij = ij0 + d4[d];
    var idx = mat.get8(ij);
    var step: matsize = 1;
    while !(ij == ij0 || idx.is('.')) {
        let d2 = i2ds[idx];
        match (d2.find_index() { it == d.opposite() }) {
            0 => { d = d2[1]; },
            1 => { d = d2[0]; },
            _ => { return Circuit.Short }, // Could happen when mat is ill-formed?
        }
        ij += d4[d];
        idx = mat.get8(ij);
        step++;
    }
    if ij == ij0 {
        if step == steps { Circuit.Full } else { Circuit.Short }
    } else {
        Circuit.Unknown
    }
}

type matids = dictionary<matsize, bool>; // Wish IJ were hashable

recursive fn visit_dot(mat: const Matrix<cid>&, dots: matids&, k: matsize) {
    if mat.a[k].is('.') && (dots.get(k) == null) {
        mat.discover_damaged_cluster(dots, k);
    }
}

recursive fn discover_damaged_cluster(mat: const Matrix<cid>&, dots: matids&, k: matsize) {
    dots.insert(k, true);
    let i = k / mat.n;
    let j = k % mat.n;
    if j > 0 { mat.visit_dot(dots, k - 1) }; // left
    if i > 0 { mat.visit_dot(dots, k - mat.n) }; // top
    if j < mat.n - 1 { mat.visit_dot(dots, k + 1) }; // right
    if i < mat.m - 1 { mat.visit_dot(dots, k + mat.n) }; // bottom
}

recursive fn undamage_cluster(mat: Matrix<cid>&, ijs: IJ[:], ij0: IJ, steps: matsize, offset: cid = 8) -> bool {
    let d0: direction = if i2ds[mat.getx(ij0 + d4[0])].contains(2) { 0 } else { 1 };
    for d1: direction in 2..4 {
        mat.set(ij0, d22i(d0, d1) + offset);
        let ij1 = ij0 + d4[5 - d1]; // one not directly connected from ij0
        block {
            let neighbors: IJ[>..] = [ij0 + d4[d1], ij1];
            mat.undamage_from(neighbors, offset);
        }
        let nbs: IJ[2]          = [ij0, ij1];
        let ds:  direction[..2] = [d1];
        if !mat.get8(ij1).is('.') {
            ds.push(i2ds[mat.get8(ij1)][0]); // Either direction works
        }
        var unknown = true;
        for d, k in ds {
            let circuit = mat.forward(nbs[k], d, steps);
            match circuit {
                Full => { return true; },
                Short => { unknown = false; break; },
                Unknown => {},
            }
        }
        if unknown {
            let ij0_ = ijs.find() { mat.get8(it).is('.') };
            if ij0_ == null || mat.undamage_cluster(ijs, ij0_, steps, offset + 8) {
                return true;
            }
        }
        for ij in ijs { // Clean the assumed map
            guard mat.get(ij) >= offset;
            mat.set(ij, c2i['.']);
        }
    }
    false
}

fn undamage_all(mat: Matrix<cid>&) {
    let steps = mat.a.fold(0 as matsize) { acc, idx => if idx.is('#') { acc } else { acc + 1 } };
    loop {
        let k0 = mat.a.find_index() { it.is('.') } as matsize;
        if k0 == -1 {
            break;
        }
        var ij0 = mat.k2ij(k0);
        let dots = matids {};
        mat.discover_damaged_cluster(dots, k0);
        let ijs: IJ[>..] = []; // Want to declare this as IJ[] but do we have to create another function?
        dots.each() { k, _ =>
            ijs.push(mat.k2ij(k));
        }
        ijs.sort() { a, b => a.i < b.i || a.i == b.i && a.j < b.j };
        mat.undamage_cluster(ijs, ij0, steps);
    }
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
