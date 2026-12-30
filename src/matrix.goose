type matsize = i32;
struct IJ { i: matsize, j: matsize }
struct Matrix<T> { a: T[], m: matsize, n: matsize } // "unknown type: T"

fn read_matrix<T, F>(input: const u8[:]) -> Matrix<T> {
    let lines = input.trim();
    var a: T[>..]  = [];
    var m: matsize = 0;
    var n: matsize = 0;
    lines.each_split('\n') {
        for c in it.trim() {
            a.push(F(c));
        }
        m += 1;
        n = it.len as matsize;
    }
    Matrix<T> { a, m, n }
}

fn k2ij<T>(mat: const Matrix<T>&, k: matsize) -> IJ {
    IJ { k / mat.n, k % mat.n }
}

fn ij2k<T>(mat: const Matrix<T>&, i: matsize, j: matsize) -> matsize {
    mat.n * i + j
}

fn ij2k<T>(mat: const Matrix<T>&, ij: IJ) -> matsize {
    mat.ij2k(ij.i, ij.j)
}

fn get<T>(mat: const Matrix<T>&, i: matsize, j: matsize) -> T {
    mat.a[mat.ij2k(i, j)]
}

fn set<T>(mat: Matrix<T>&, i: matsize, j: matsize, x: T) {
    mat.a[mat.ij2k(i, j)] = x;
}

fn get<T>(mat: const Matrix<T>&, ij: IJ) -> T {
    mat.get(ij.i, ij.j)
}

fn set<T>(mat: Matrix<T>&, ij: IJ, x: T) {
    mat.set(ij.i, ij.j, x)
}

fn pprint<T, F>(mat: const Matrix<T>&, lo: IJ = IJ { 0, 0 }, hi: IJ = IJ { -1, -1 }) {
    let s: u8[>..] = "";
    let hi = if hi == (IJ { -1, -1 }) { IJ { mat.m, mat.n } } else { hi };
    for i in lo.i..hi.i {
        for j in lo.j..hi.j {
            s.push(F(mat.get(i, j)));
        }
        s.push('\n');
    }
    print(s[..s.len - 1]);
}

fn pprint(mat: const Matrix<bool>&, lo: IJ = IJ { 0, 0 }, hi: IJ = IJ { 0, 0 }) {
    mat.pprint(lo, hi) { if it { 'o' } else { 'x' } };
}

type direction = i8; // left, up, right, bottom
const d4 = [IJ { 0, -1 }, IJ { -1, 0 }, IJ { 0, 1 }, IJ { 1, 0 }];

fn opposite(d: direction) -> direction {
    (d + 2) % 4
}
